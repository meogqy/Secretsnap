#!/usr/bin/env python3
"""
Luban Lock — batch-generate app icons, heroes, and onboarding art via LaoZhang
compatible `POST {base}/images/generations`, then optionally install into
ios_en Assets.xcassets and Android drawable-xxhdpi.

Setup:
  cp .env.example .env   # add LAOZHANG_API_KEY
  python3 -m pip install --user requests aiohttp Pillow

Examples:
  python3 laozhang_gpt_image2_batch.py --dry-run
  python3 laozhang_gpt_image2_batch.py --category onboarding --limit 1
  python3 laozhang_gpt_image2_batch.py --slug onboarding_hero_3 --install
  python3 laozhang_gpt_image2_batch.py --force --install
  python3 laozhang_gpt_image2_batch.py --install --platform ios
"""
from __future__ import annotations

import argparse
import asyncio
import base64
import json
import os
import re
import sys
import time
from dataclasses import dataclass, field
from io import BytesIO
from pathlib import Path
from typing import Any, Optional, Union

import requests

ROOT = Path(__file__).resolve().parent
IOS_EN = ROOT / "ios_en"
sys.path.insert(0, str(ROOT / "scripts"))
from load_env import load_root_dotenv  # noqa: E402

load_root_dotenv(ROOT)

try:
    import aiohttp
except ImportError:
    aiohttp = None  # type: ignore[assignment]

DEFAULT_JSON = ROOT / "generate_config.json"
STAGING_DIR = ROOT / "generated_assets"
ASSETS_DIR = ROOT / "iOS/SecretSnap/Resources/Assets.xcassets"
DEFAULT_BASE = (os.getenv("LAOZHANG_BASE_URL") or "https://api.laozhang.ai/v1").rstrip("/")
DEFAULT_MAX_BYTES = 900 * 1024  # icons/heroes can be larger than web thumbnails


def _decode_b64(b64: str) -> bytes:
    v = b64
    if "base64" in v[:30]:
        m = re.match(r"^data:([^;]+);base64,(.*)$", v, re.DOTALL)
        if m:
            v = m.group(2)
    v = v.replace("\n", "").replace("\r", "")
    pad = (4 - len(v) % 4) % 4
    v += "=" * pad
    return base64.b64decode(v)


def _build_body(
    *,
    model: str,
    prompt: str,
    n: int,
    size: str,
    quality: str,
    output_format: str,
    output_compression: Optional[int],
) -> dict[str, Any]:
    body: dict[str, Any] = {"model": model, "prompt": prompt, "n": n}
    if size:
        body["size"] = size
    if quality:
        body["quality"] = quality
    of = (output_format or "").strip().lower()
    if of in ("jpeg", "jpg", "png", "webp"):
        if of == "jpg":
            of = "jpeg"
        body["output_format"] = of
        if of in ("jpeg", "webp") and output_compression is not None and 0 <= output_compression <= 100:
            body["output_compression"] = output_compression
    return body


@dataclass
class AssetItem:
    idx_in_all: int
    slug: str
    prompt: str
    model: str
    api_size: str
    output_size: tuple[int, int]
    out_path: Path
    derive_from: str = ""
    install: list[dict[str, Any]] = field(default_factory=list)
    category: str = ""


def _load_image(raw: bytes):
    from PIL import Image

    return Image.open(BytesIO(raw))


def _ensure_rgb(im) -> Any:
    from PIL import Image

    if im.mode == "RGB":
        return im
    if im.mode == "RGBA":
        bg = Image.new("RGB", im.size, 0xFF_FFFF)
        bg.paste(im, mask=im.split()[-1])
        return bg
    if im.mode == "P" and "transparency" in im.info:
        return im.convert("RGBA")
    return im.convert("RGB")


def _resize_to(im, size: tuple[int, int]):
    from PIL import Image

    if im.size == size:
        return im
    return im.resize(size, Image.Resampling.LANCZOS)


def _encode_png(im, max_bytes: int) -> bytes:
    from PIL import Image, ImageOps

    w0, h0 = im.size
    best = b""
    last = b""
    for scale in (1.0, 0.92, 0.85, 0.75, 0.65):
        work = (
            im
            if scale >= 1.0
            else ImageOps.contain(
                im,
                (max(64, int(w0 * scale)), max(64, int(h0 * scale))),
                method=Image.Resampling.LANCZOS,
            )
        )
        for n_colors in (None, 256, 128):
            buf = BytesIO()
            if n_colors is None:
                s = _ensure_rgb(work) if work.mode not in ("RGB", "L") else work.convert("RGB")
                s.save(buf, "PNG", optimize=True, compress_level=9)
            else:
                p = _ensure_rgb(work).quantize(
                    colors=n_colors,
                    method=Image.Quantize.MEDIANCUT,
                    dither=Image.Dither.FLOYDSTEINBERG,
                )
                p.save(buf, "PNG", optimize=True, compress_level=9)
            out = buf.getvalue()
            last = out
            if not best or len(out) < len(best):
                best = out
            if max_bytes <= 0 or len(out) <= max_bytes:
                return out
    return best or last


def postprocess_bytes(raw: bytes, out_path: Path, output_size: tuple[int, int], max_bytes: int) -> bytes:
    im = _load_image(raw)
    try:
        if output_size:
            im = _resize_to(im, output_size)
        if max_bytes <= 0:
            buf = BytesIO()
            im.save(buf, "PNG", optimize=True)
            return buf.getvalue()
        return _encode_png(im, max_bytes)
    finally:
        im.close()


def derive_from_staging(
    slug: str,
    source_slug: str,
    output_size: tuple[int, int],
    out_path: Path,
    max_bytes: int,
    staging_dir: Path,
) -> bytes:
    src = staging_dir / f"{source_slug}.png"
    if not src.is_file():
        raise FileNotFoundError(f"deriveFrom 源图不存在: {src}（请先生成 {source_slug}）")
    raw = src.read_bytes()
    final = postprocess_bytes(raw, out_path, output_size, max_bytes)
    out_path.write_bytes(final)
    return final


def _fetch_one_sync(**kwargs) -> bytes:
    body = _build_body(
        model=kwargs["model"],
        prompt=kwargs["prompt"],
        n=kwargs["n"],
        size=kwargs["size"],
        quality=kwargs["quality"],
        output_format=kwargs["output_format"],
        output_compression=kwargs["output_compression"],
    )
    r = requests.post(
        f"{kwargs['base']}/images/generations",
        headers={"Authorization": f"Bearer {kwargs['key']}", "Content-Type": "application/json"},
        json=body,
        timeout=kwargs["timeout"],
    )
    try:
        data = r.json()
    except Exception as exc:  # noqa: BLE001
        raise RuntimeError(f"非 JSON 响应: HTTP {r.status_code} {r.text[:2000]!r}") from exc
    if r.status_code != 200:
        raise RuntimeError(f"HTTP {r.status_code}: {data!r}")
    d0 = (data.get("data") or [None])[0]
    if not d0:
        raise RuntimeError(f"无 data[0]: {data!r}")
    b64 = d0.get("b64_json")
    if b64:
        return _decode_b64(b64)
    u = d0.get("url")
    if u:
        img = requests.get(u, timeout=120)
        if img.status_code != 200:
            raise RuntimeError(f"下载 url 失败 HTTP {img.status_code}")
        return img.content
    raise RuntimeError(f"无 b64_json 与 url: {d0!r}")


async def _read_generation_response(r: "aiohttp.ClientResponse", session: "aiohttp.ClientSession", timeout: float) -> bytes:
    if r.status != 200:
        t = await r.text()
        raise RuntimeError(f"HTTP {r.status}: {t[:2000]!r}")
    data = await r.json()
    d0 = (data.get("data") or [None])[0]
    if not d0:
        raise RuntimeError(f"无 data[0]: {data!r}")
    b64 = d0.get("b64_json")
    if b64:
        return _decode_b64(b64)
    u = d0.get("url")
    if u:
        async with session.get(u, timeout=timeout) as gr:
            if gr.status != 200:
                raise RuntimeError(f"下载 url 失败 HTTP {gr.status}")
            return await gr.read()
    raise RuntimeError(f"无 b64_json 与 url: {d0!r}")


async def _fetch_one_async(session: "aiohttp.ClientSession", **kwargs) -> bytes:
    body = _build_body(
        model=kwargs["model"],
        prompt=kwargs["prompt"],
        n=kwargs["n"],
        size=kwargs["size"],
        quality=kwargs["quality"],
        output_format=kwargs["output_format"],
        output_compression=kwargs["output_compression"],
    )
    t = aiohttp.ClientTimeout(total=None, sock_read=kwargs["timeout"], sock_connect=60)
    async with session.post(
        f"{kwargs['base']}/images/generations",
        headers={"Authorization": f"Bearer {kwargs['key']}", "Content-Type": "application/json"},
        json=body,
        timeout=t,
    ) as r:
        return await _read_generation_response(r, session, min(120.0, kwargs["timeout"]))


async def _run_fetch_batch(items: list[AssetItem], **params) -> list[tuple[AssetItem, Optional[int], str]]:
    if aiohttp is None:
        raise RuntimeError("请安装 aiohttp: pip install aiohttp")
    sem = asyncio.Semaphore(max(1, int(params["concurrency"])))
    results: list[tuple[AssetItem, Optional[int], str]] = []
    n_conn = max(8, int(params["concurrency"]) * 2)
    conn = aiohttp.TCPConnector(limit=n_conn, limit_per_host=n_conn)
    t_out = aiohttp.ClientTimeout(total=None, sock_read=params["timeout"] + 30, sock_connect=60)

    async def one(item: AssetItem, session: "aiohttp.ClientSession") -> None:
        last_err = ""
        for attempt in range(params["retries"] + 1):
            try:
                if item.derive_from:
                    async with sem:
                        final = await asyncio.to_thread(
                            derive_from_staging,
                            item.slug,
                            item.derive_from,
                            item.output_size,
                            item.out_path,
                            params["max_bytes"],
                            params["staging_dir"],
                        )
                else:
                    async with sem:
                        raw = await _fetch_one_async(
                            session,
                            key=params["key"],
                            base=params["base"],
                            model=item.model,
                            prompt=item.prompt,
                            n=1,
                            size=item.api_size,
                            quality=params["quality"],
                            output_format=params["output_format"],
                            output_compression=params["output_compression"],
                            timeout=params["timeout"],
                        )
                    final = postprocess_bytes(raw, item.out_path, item.output_size, params["max_bytes"])
                    item.out_path.write_bytes(final)
                if params["sleep_on_success"] > 0:
                    await asyncio.sleep(params["sleep_on_success"])
                results.append((item, len(final), ""))
                return
            except Exception as exc:  # noqa: BLE001
                last_err = str(exc)
                if attempt < params["retries"]:
                    wait = 2.0 * (2**attempt) + 0.2 * (hash(item.slug) % 5)
                    await asyncio.sleep(min(wait, 30.0))
        results.append((item, None, last_err or "unknown error"))

    async with aiohttp.ClientSession(connector=conn, timeout=t_out) as session:
        await asyncio.gather(*(one(it, session) for it in items))
    return results


def _run_fetch_serial(items: list[AssetItem], **params) -> list[tuple[AssetItem, Optional[int], str]]:
    out: list[tuple[AssetItem, Optional[int], str]] = []
    for item in items:
        last_err = ""
        for attempt in range(params["retries"] + 1):
            try:
                if item.derive_from:
                    final = derive_from_staging(
                        item.slug,
                        item.derive_from,
                        item.output_size,
                        item.out_path,
                        params["max_bytes"],
                        params["staging_dir"],
                    )
                else:
                    raw = _fetch_one_sync(
                        key=params["key"],
                        base=params["base"],
                        model=item.model,
                        prompt=item.prompt,
                        n=1,
                        size=item.api_size,
                        quality=params["quality"],
                        output_format=params["output_format"],
                        output_compression=params["output_compression"],
                        timeout=params["timeout"],
                    )
                    final = postprocess_bytes(raw, item.out_path, item.output_size, params["max_bytes"])
                    item.out_path.write_bytes(final)
                if params["sleep_on_success"] > 0:
                    time.sleep(params["sleep_on_success"])
                out.append((item, len(final), ""))
                last_err = ""
                break
            except Exception as exc:  # noqa: BLE001
                last_err = str(exc)
                if attempt < params["retries"]:
                    time.sleep(2.0 * (2**attempt))
        if last_err:
            out.append((item, None, last_err))
    return out


def _write_imageset_contents(folder: Path, filename: str) -> None:
    contents = {
        "images": [{"filename": filename, "idiom": "universal", "scale": "1x"}],
        "info": {"author": "xcode", "version": 1},
    }
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n", encoding="utf-8")


def install_asset(item: AssetItem, *, platform: str) -> list[str]:
    """Copy staging PNG into iOS/Android targets. Returns log lines."""
    src = item.out_path
    if not src.is_file() or src.stat().st_size < 50:
        raise FileNotFoundError(f"staging 文件不存在或过小: {src}")
    logs: list[str] = []
    for target in item.install:
        tp = (target.get("platform") or "").strip().lower()
        if platform not in ("all", tp):
            continue
        ttype = (target.get("type") or "file").strip().lower()
        if ttype == "imageset":
            imageset = target["imageset"]
            filename = target["filename"]
            folder = ASSETS_DIR / imageset
            folder.mkdir(parents=True, exist_ok=True)
            for stale in folder.glob("*.png"):
                if stale.name != filename:
                    stale.unlink()
            dest = folder / filename
            dest.write_bytes(src.read_bytes())
            _write_imageset_contents(folder, filename)
            logs.append(f"ios imageset → {dest}")
        elif ttype == "appicon":
            imageset = target["imageset"]
            filename = target["filename"]
            folder = ASSETS_DIR / imageset
            folder.mkdir(parents=True, exist_ok=True)
            dest = folder / filename
            dest.write_bytes(src.read_bytes())
            logs.append(f"ios appicon → {dest}")
        elif ttype == "file":
            rel = target["path"]
            dest = ROOT / rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(src.read_bytes())
            logs.append(f"android/file → {dest}")
    return logs


def _parse_output_size(raw: Any) -> tuple[int, int]:
    if isinstance(raw, (list, tuple)) and len(raw) == 2:
        return int(raw[0]), int(raw[1])
    if isinstance(raw, str) and "x" in raw.lower():
        a, _, b = raw.lower().partition("x")
        return int(a), int(b)
    return 1024, 1024


def _build_prompt(style_prefix: str, prompt: str) -> str:
    p = prompt.strip()
    sp = (style_prefix or "").strip()
    if not sp:
        return p
    return f"{sp} {p}"


def main() -> int:
    ap = argparse.ArgumentParser(description="SecretSnap — LaoZhang 批量生成 Silent Archive 配图并安装到 iOS / Android")
    ap.add_argument("--config", "--json", dest="json", type=Path, default=DEFAULT_JSON, help="资源清单 JSON（generate_config.json）")
    ap.add_argument("--output_dir", "--out-dir", dest="out_dir", type=Path, default=STAGING_DIR, help="生成图暂存目录")
    ap.add_argument("--offset", type=int, default=0)
    ap.add_argument("--limit", type=int, default=0, help="0=全部")
    ap.add_argument("--slug", default="", help="只处理指定 fileSlug，可逗号分隔")
    ap.add_argument("--category", default="", help="过滤: icon, hero, onboarding")
    ap.add_argument("--force", action="store_true", help="覆盖已存在的 staging 文件")
    ap.add_argument("--install", action="store_true", help="生成后安装到 Assets.xcassets / Android")
    ap.add_argument("--platform", choices=["all", "ios", "android"], default="all")
    ap.add_argument("--model", default="", help="覆盖全部 model")
    ap.add_argument("--size", default=os.getenv("LAOZHANG_IMAGE_SIZE", "").strip(), help="全局 api size 覆盖")
    ap.add_argument("--quality", default=os.getenv("LAOZHANG_IMAGE_QUALITY", "").strip())
    ap.add_argument("--output-format", default=os.getenv("LAOZHANG_IMAGE_API_FORMAT", "jpeg").strip().lower())
    ap.add_argument("--output-compression", type=int, default=int(os.getenv("LAOZHANG_IMAGE_OUT_COMPRESSION", "85")))
    ap.add_argument("--max-bytes", type=int, default=int(os.getenv("LAOZHANG_MAX_IMAGE_BYTES", str(DEFAULT_MAX_BYTES))))
    ap.add_argument("--concurrency", type=int, default=int(os.getenv("LAOZHANG_IMAGE_CONCURRENCY", "3")))
    ap.add_argument("--no-async-batch", dest="use_async", action="store_false", default=True)
    ap.add_argument("--sleep", type=float, default=0.5, help="每条成功后休眠，减轻限流")
    ap.add_argument("--timeout", type=float, default=300.0)
    ap.add_argument("--retries", type=int, default=2)
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    if not args.json.is_file():
        print(f"找不到清单: {args.json}", file=sys.stderr)
        return 1

    style_prefix, default_model, words = _load_manifest_full(args.json)
    slug_filter = {s.strip() for s in args.slug.split(",") if s.strip()}
    cat_filter = (args.category or "").strip().lower()

    start = max(0, args.offset)
    end = len(words) if not args.limit else min(len(words), start + max(0, args.limit))
    slice_ = words[start:end]

    filtered: list[dict] = []
    for it in slice_:
        slug = (it.get("fileSlug") or "").strip()
        if slug_filter and slug not in slug_filter:
            continue
        if cat_filter and (it.get("category") or "").strip().lower() != cat_filter:
            continue
        filtered.append(it)

    if args.dry_run:
        print(f"dry-run: {len(filtered)} 条 (manifest={args.json})", file=sys.stderr)
        for it in filtered:
            derive = it.get("deriveFrom") or ""
            tag = f" [derive:{derive}]" if derive else ""
            print(f"  - {it.get('fileSlug')} ({it.get('category')}){tag}")
        if args.install:
            print("  install: ios + android targets per manifest", file=sys.stderr)
        return 0

    key = (os.getenv("LAOZHANG_API_KEY") or os.getenv("OPENAI_API_KEY") or "").strip()
    base = (os.getenv("LAOZHANG_BASE_URL") or DEFAULT_BASE).rstrip("/")
    if not key:
        print("请设置 LAOZHANG_API_KEY（可在项目根 .env 中配置）", file=sys.stderr)
        print("  cp .env.example .env", file=sys.stderr)
        return 1

    args.out_dir.mkdir(parents=True, exist_ok=True)
    default_model = (args.model or default_model or "gpt-image-2").strip()

    to_fetch: list[AssetItem] = []
    skipped = 0
    for i, it in enumerate(filtered):
        slug = (it.get("fileSlug") or "").strip()
        derive_from = (it.get("deriveFrom") or "").strip()
        prompt = _build_prompt(style_prefix, it.get("prompt") or "")
        if not slug:
            continue
        if not derive_from and not prompt:
            print(f"跳过 {slug}: 无 prompt 且无 deriveFrom", file=sys.stderr)
            continue
        api_size = (args.size or it.get("apiSize") or "1024x1024").strip()
        output_size = _parse_output_size(it.get("outputSize") or api_size)
        out_path = args.out_dir / f"{slug}.png"
        if not args.force and out_path.is_file() and out_path.stat().st_size > 100:
            print(f"[skip] {slug} 已存在 staging", flush=True)
            skipped += 1
            if args.install:
                item = AssetItem(
                    idx_in_all=i,
                    slug=slug,
                    prompt=prompt,
                    model="",
                    api_size=api_size,
                    output_size=output_size,
                    out_path=out_path,
                    derive_from=derive_from,
                    install=list(it.get("install") or []),
                    category=(it.get("category") or ""),
                )
                for line in install_asset(item, platform=args.platform):
                    print(f"  {line}", flush=True)
            continue
        to_fetch.append(
            AssetItem(
                idx_in_all=i,
                slug=slug,
                prompt=prompt,
                model=(args.model or it.get("model") or default_model).strip(),
                api_size=api_size,
                output_size=output_size,
                out_path=out_path,
                derive_from=derive_from,
                install=list(it.get("install") or []),
                category=(it.get("category") or ""),
            )
        )

    if not to_fetch:
        print(f"完成: 跳过 {skipped}，无待生成项。staging → {args.out_dir.resolve()}", flush=True)
        return 0

    of = (args.output_format or "jpeg").strip().lower()
    if of in ("", "none"):
        of = ""
    if of == "jpg":
        of = "jpeg"
    oc: Optional[int] = args.output_compression if of in ("jpeg", "webp") else None

    params = {
        "key": key,
        "base": base,
        "quality": (args.quality or "").strip(),
        "output_format": of,
        "output_compression": oc,
        "timeout": args.timeout,
        "retries": args.retries,
        "max_bytes": max(0, int(args.max_bytes)),
        "sleep_on_success": args.sleep,
        "concurrency": max(1, int(args.concurrency)),
        "staging_dir": args.out_dir,
    }

    if args.use_async and aiohttp is not None:
        results = asyncio.run(_run_fetch_batch(to_fetch, **params))
    else:
        if args.use_async and aiohttp is None:
            print("aiohttp 未安装，改用串行", file=sys.stderr)
        results = _run_fetch_serial(to_fetch, **params)

    failed: list[str] = []
    for item, nbytes, err in sorted(results, key=lambda x: x[0].idx_in_all):
        if err or nbytes is None:
            print(f"[fail] {item.slug}: {err[:500] if err else 'unknown'}", file=sys.stderr)
            failed.append(f"{item.slug}: {err}")
            continue
        print(f"[ok] {item.slug} ({nbytes} B) → {item.out_path}", flush=True)
        if args.install:
            try:
                for line in install_asset(item, platform=args.platform):
                    print(f"  {line}", flush=True)
            except Exception as exc:  # noqa: BLE001
                print(f"[install-fail] {item.slug}: {exc}", file=sys.stderr)
                failed.append(f"{item.slug} install: {exc}")

    ok = skipped + len(to_fetch) - len(failed)
    print(f"完成: 成功/跳过 {ok}，失败 {len(failed)}", flush=True)
    return 0 if not failed else 1


def _load_manifest_full(path: Path) -> tuple[str, str, list[dict]]:
    raw = json.loads(path.read_text(encoding="utf-8"))
    items = raw.get("assets") or raw.get("words") or []
    return (
        (raw.get("stylePrefix") or "").strip(),
        (raw.get("defaultModel") or "gpt-image-2").strip(),
        list(items),
    )


if __name__ == "__main__":
    raise SystemExit(main())
