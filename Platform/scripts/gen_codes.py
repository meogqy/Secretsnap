"""CLI: generate activation codes and print them as plain text.

Usage:
    uv run python -m scripts.gen_codes --tier LIFETIME --count 10
    uv run python -m scripts.gen_codes --tier MONTHLY --count 100 --batch 2026-Q3
    uv run python -m scripts.gen_codes --tier YEARLY --count 5 --out codes.txt
"""
from __future__ import annotations

import argparse
import asyncio
import sys
from datetime import datetime, timezone
from pathlib import Path

# Make the package importable when running from /Platform
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from sqlalchemy import select  # noqa: E402

from luban_api.config import get_settings  # noqa: E402
from luban_api.db import close_db, get_session_factory, init_db  # noqa: E402
from luban_api.models.activation_code import ActivationCode  # noqa: E402
from luban_api.models.enums import Tier  # noqa: E402
from luban_api.security import hash_code  # noqa: E402
from luban_api.services.code_gen import generate_codes  # noqa: E402


async def run(tier: Tier, count: int, batch: str | None, note: str | None, out: Path | None) -> None:
    init_db()
    settings = get_settings()
    factory = get_session_factory()

    generated = generate_codes(tier, count)

    # De-dup against DB
    async with factory() as session:
        existing = (
            await session.execute(
                select(ActivationCode.code_hash).where(
                    ActivationCode.code_hash.in_([c.code_hash for c in generated])
                )
            )
        ).scalars().all()
        existing_set = set(existing)

    fresh = [c for c in generated if c.code_hash not in existing_set]
    if not fresh:
        print("All generated codes already exist in the DB. Try again.")
        return

    async with factory() as session:
        for c in fresh:
            session.add(
                ActivationCode(
                    code_hash=c.code_hash,
                    tier=tier.value,
                    batch=batch,
                    note=note,
                )
            )
        await session.commit()

    # Print
    print(f"Generated {len(fresh)} {tier.value} codes (batch={batch!r}):")
    print()
    lines = [f"# Luban Lock {tier.value} codes — {datetime.now(timezone.utc).isoformat()}", f"# tier={tier.value} batch={batch!r}", ""]
    for c in fresh:
        print(c.code)
        lines.append(c.code)
    if out is not None:
        out.write_text("\n".join(lines) + "\n", encoding="utf-8")
        print(f"\nWrote {len(fresh)} codes to {out}")

    await close_db()


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--tier", required=True, choices=[t.value for t in Tier if t != Tier.FREE])
    p.add_argument("--count", required=True, type=int)
    p.add_argument("--batch", default=None)
    p.add_argument("--note", default=None)
    p.add_argument("--out", default=None, help="Write plain codes to this file (in addition to stdout)")
    args = p.parse_args()

    if args.count <= 0 or args.count > 10_000:
        print("count must be 1..10000", file=sys.stderr)
        sys.exit(1)

    asyncio.run(run(Tier(args.tier), args.count, args.batch, args.note, Path(args.out) if args.out else None))


if __name__ == "__main__":
    main()
