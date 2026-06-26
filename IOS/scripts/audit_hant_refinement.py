#!/usr/bin/env python3
"""Audit zh-Hant in master.csv for suspected machine conversion from zh-Hans.

Detects rows where zh-Hans and zh-Hant are identical and contain mainland
terminology markers (设置、备份、视频, etc.).

Usage:
  python3 scripts/audit_hant_refinement.py
  python3 scripts/audit_hant_refinement.py --write-report
  python3 scripts/audit_hant_refinement.py --write-terms
"""

from __future__ import annotations

import argparse
import csv
import json
import re
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MASTER_CSV = ROOT / "data/translations/master.csv"
REPORT_PATH = ROOT / "docs/localization/TODO_REFINEMENT_HANT.md"
TERMS_JSON = ROOT / "data/translations/hans_to_hant_terms.json"
TERMS_CSV = ROOT / "data/translations/hans_to_hant_terms.csv"

# High-frequency mainland terms that should differ in Taiwan Traditional Chinese.
# Grouped by product priority (P0 highest).
TERM_GROUPS: dict[str, list[str]] = {
    "P0_security_settings": [
        "设置", "隐私", "备份", "权限", "解锁", "锁定", "密码", "诱饵", "保险库",
        "保险箱", "验证", "密钥", "指纹",
    ],
    "P1_core_flow": [
        "确认", "选项", "启动", "恢复", "删除", "导入", "导出", "存储", "默认",
        "重置", "跳过", "继续", "刷新", "创建", "编辑", "查看", "选择",
    ],
    "P2_media_vault": [
        "视频", "相册", "音频", "图片", "文件", "原件", "重复", "滤镜", "录制",
    ],
    "P3_system_product": [
        "应用", "设备", "软件", "网络", "信息", "屏幕", "内存", "服务器", "支持",
        "启用", "禁用", "配置", "日志", "错误", "订阅", "购买", "免费", "试用",
        "升级", "安装", "运行", "后台", "推送", "进程", "扫描", "检测", "识别",
        "优化", "占用", "下载", "上传", "连接", "文件夹", "账户", "注册", "登录",
        "缓存", "加载", "搜索", "浏览", "压缩", "质量", "语言",
    ],
    "P4_ui_misc": [
        "关于", "帮助", "联系", "保存", "打开", "关闭", "添加", "调整", "亮度",
        "对比度", "饱和度", "阴影", "色调", "光泽", "高光", "中止", "备注", "显示",
        "隐藏", "发送", "复制", "磁盘",
    ],
}

ALL_MARKERS: list[str] = [t for terms in TERM_GROUPS.values() for t in terms]

# Taiwan Traditional Chinese replacements (longest phrases first when applying).
# priority mirrors TERM_GROUPS; notes explain TW usage.
HANS_TO_HANT_TERMS: list[dict[str, str]] = [
    # P0 — security & settings
    {"hans": "保险库", "hant": "保險庫", "priority": "P0", "notes": "vault"},
    {"hans": "保险箱", "hant": "保險箱", "priority": "P0", "notes": "safe / vault UI"},
    {"hans": "诱饵密码", "hant": "誘餌密碼", "priority": "P0", "notes": "decoy password"},
    {"hans": "诱饵", "hant": "誘餌", "priority": "P0", "notes": "decoy"},
    {"hans": "备份密码", "hant": "備份密碼", "priority": "P0", "notes": "backup password"},
    {"hans": "备份", "hant": "備份", "priority": "P0", "notes": "backup noun/verb"},
    {"hans": "密码", "hant": "密碼", "priority": "P0", "notes": "password"},
    {"hans": "权限", "hant": "權限", "priority": "P0", "notes": "permission"},
    {"hans": "解锁", "hant": "解鎖", "priority": "P0", "notes": "unlock"},
    {"hans": "锁定", "hant": "鎖定", "priority": "P0", "notes": "lock"},
    {"hans": "设置", "hant": "設定", "priority": "P0", "notes": "settings (TW prefers 設定 over 設置)"},
    {"hans": "密钥", "hant": "金鑰", "priority": "P0", "notes": "cryptographic key"},
    {"hans": "验证", "hant": "驗證", "priority": "P0", "notes": "verify"},
    {"hans": "指纹", "hant": "指紋", "priority": "P0", "notes": "fingerprint"},
    {"hans": "隐藏", "hant": "隱藏", "priority": "P0", "notes": "hide"},
    {"hans": "显示", "hant": "顯示", "priority": "P0", "notes": "show"},
    # P1 — core flows
    {"hans": "确认", "hant": "確認", "priority": "P1", "notes": "confirm"},
    {"hans": "选项", "hant": "選項", "priority": "P1", "notes": "option"},
    {"hans": "启动", "hant": "啟動", "priority": "P1", "notes": "launch/start"},
    {"hans": "恢复", "hant": "還原", "priority": "P1", "notes": "restore (backup context)"},
    {"hans": "删除", "hant": "刪除", "priority": "P1", "notes": "delete"},
    {"hans": "导入", "hant": "匯入", "priority": "P1", "notes": "import (TW 匯入)"},
    {"hans": "导出", "hant": "匯出", "priority": "P1", "notes": "export (TW 匯出)"},
    {"hans": "存储", "hant": "儲存", "priority": "P1", "notes": "storage/store"},
    {"hans": "默认", "hant": "預設", "priority": "P1", "notes": "default"},
    {"hans": "重置", "hant": "重設", "priority": "P1", "notes": "reset"},
    {"hans": "跳过", "hant": "略過", "priority": "P1", "notes": "skip"},
    {"hans": "继续", "hant": "繼續", "priority": "P1", "notes": "continue"},
    {"hans": "刷新", "hant": "重新整理", "priority": "P1", "notes": "refresh"},
    {"hans": "创建", "hant": "建立", "priority": "P1", "notes": "create (TW 建立)"},
    {"hans": "编辑", "hant": "編輯", "priority": "P1", "notes": "edit"},
    {"hans": "查看", "hant": "檢視", "priority": "P1", "notes": "view"},
    {"hans": "选择", "hant": "選擇", "priority": "P1", "notes": "choose/select"},
    # P2 — media
    {"hans": "系统相册", "hant": "系統相簿", "priority": "P2", "notes": "system photo library"},
    {"hans": "相册", "hant": "相簿", "priority": "P2", "notes": "album (TW 相簿)"},
    {"hans": "视频", "hant": "影片", "priority": "P2", "notes": "video (TW 影片)"},
    {"hans": "音频", "hant": "音訊", "priority": "P2", "notes": "audio"},
    {"hans": "图片", "hant": "圖片", "priority": "P2", "notes": "image"},
    {"hans": "文件", "hant": "檔案", "priority": "P2", "notes": "file (TW 檔案)"},
    {"hans": "原件", "hant": "原始檔", "priority": "P2", "notes": "original file"},
    {"hans": "重复项", "hant": "重複項目", "priority": "P2", "notes": "duplicate items"},
    {"hans": "重复", "hant": "重複", "priority": "P2", "notes": "duplicate"},
    {"hans": "滤镜", "hant": "濾鏡", "priority": "P2", "notes": "filter"},
    {"hans": "录制", "hant": "錄製", "priority": "P2", "notes": "record"},
    {"hans": "马赛克", "hant": "馬賽克", "priority": "P2", "notes": "mosaic"},
    # P3 — system / product
    {"hans": "应用", "hant": "App", "priority": "P3", "notes": "app; use App or 應用程式 by context"},
    {"hans": "应用程序", "hant": "應用程式", "priority": "P3", "notes": "application"},
    {"hans": "设备", "hant": "裝置", "priority": "P3", "notes": "device"},
    {"hans": "软件", "hant": "軟體", "priority": "P3", "notes": "software"},
    {"hans": "网络", "hant": "網路", "priority": "P3", "notes": "network"},
    {"hans": "信息", "hant": "資訊", "priority": "P3", "notes": "information"},
    {"hans": "屏幕", "hant": "螢幕", "priority": "P3", "notes": "screen"},
    {"hans": "内存", "hant": "記憶體", "priority": "P3", "notes": "memory"},
    {"hans": "服务器", "hant": "伺服器", "priority": "P3", "notes": "server"},
    {"hans": "支持", "hant": "支援", "priority": "P3", "notes": "support"},
    {"hans": "启用", "hant": "啟用", "priority": "P3", "notes": "enable"},
    {"hans": "禁用", "hant": "停用", "priority": "P3", "notes": "disable"},
    {"hans": "配置", "hant": "設定", "priority": "P3", "notes": "configuration"},
    {"hans": "日志", "hant": "記錄檔", "priority": "P3", "notes": "log file"},
    {"hans": "错误", "hant": "錯誤", "priority": "P3", "notes": "error"},
    {"hans": "订阅", "hant": "訂閱", "priority": "P3", "notes": "subscription"},
    {"hans": "购买", "hant": "購買", "priority": "P3", "notes": "purchase"},
    {"hans": "免费", "hant": "免費", "priority": "P3", "notes": "free"},
    {"hans": "试用", "hant": "試用", "priority": "P3", "notes": "trial"},
    {"hans": "升级", "hant": "升級", "priority": "P3", "notes": "upgrade"},
    {"hans": "安装", "hant": "安裝", "priority": "P3", "notes": "install"},
    {"hans": "运行", "hant": "執行", "priority": "P3", "notes": "run/execute"},
    {"hans": "后台", "hant": "背景", "priority": "P3", "notes": "background"},
    {"hans": "推送", "hant": "推播", "priority": "P3", "notes": "push notification"},
    {"hans": "进程", "hant": "程序", "priority": "P3", "notes": "process (TW 程序)"},
    {"hans": "扫描", "hant": "掃描", "priority": "P3", "notes": "scan"},
    {"hans": "检测", "hant": "偵測", "priority": "P3", "notes": "detect"},
    {"hans": "识别", "hant": "辨識", "priority": "P3", "notes": "recognize"},
    {"hans": "优化", "hant": "最佳化", "priority": "P3", "notes": "optimize"},
    {"hans": "占用", "hant": "佔用", "priority": "P3", "notes": "occupy/usage"},
    {"hans": "下载", "hant": "下載", "priority": "P3", "notes": "download"},
    {"hans": "上传", "hant": "上傳", "priority": "P3", "notes": "upload"},
    {"hans": "连接", "hant": "連線", "priority": "P3", "notes": "connection"},
    {"hans": "文件夹", "hant": "資料夾", "priority": "P3", "notes": "folder"},
    {"hans": "账户", "hant": "帳號", "priority": "P3", "notes": "account"},
    {"hans": "注册", "hant": "註冊", "priority": "P3", "notes": "register"},
    {"hans": "登录", "hant": "登入", "priority": "P3", "notes": "log in"},
    {"hans": "缓存", "hant": "快取", "priority": "P3", "notes": "cache"},
    {"hans": "加载", "hant": "載入", "priority": "P3", "notes": "load"},
    {"hans": "搜索", "hant": "搜尋", "priority": "P3", "notes": "search"},
    {"hans": "浏览", "hant": "瀏覽", "priority": "P3", "notes": "browse"},
    {"hans": "压缩", "hant": "壓縮", "priority": "P3", "notes": "compress"},
    {"hans": "质量", "hant": "品質", "priority": "P3", "notes": "quality"},
    {"hans": "语言", "hant": "語言", "priority": "P3", "notes": "language"},
    # P4 — misc UI / editing
    {"hans": "关于", "hant": "關於", "priority": "P4", "notes": "about"},
    {"hans": "帮助", "hant": "說明", "priority": "P4", "notes": "help (TW UI often 說明)"},
    {"hans": "联系", "hant": "聯絡", "priority": "P4", "notes": "contact"},
    {"hans": "保存", "hant": "儲存", "priority": "P4", "notes": "save"},
    {"hans": "打开", "hant": "開啟", "priority": "P4", "notes": "open"},
    {"hans": "关闭", "hant": "關閉", "priority": "P4", "notes": "close"},
    {"hans": "添加", "hant": "加入", "priority": "P4", "notes": "add (TW 加入)"},
    {"hans": "调整", "hant": "調整", "priority": "P4", "notes": "adjust"},
    {"hans": "亮度", "hant": "亮度", "priority": "P4", "notes": "brightness (same glyph)"},
    {"hans": "对比度", "hant": "對比度", "priority": "P4", "notes": "contrast"},
    {"hans": "饱和度", "hant": "飽和度", "priority": "P4", "notes": "saturation"},
    {"hans": "阴影", "hant": "陰影", "priority": "P4", "notes": "shadows"},
    {"hans": "色调", "hant": "色調", "priority": "P4", "notes": "tint"},
    {"hans": "光泽", "hant": "光澤", "priority": "P4", "notes": "brilliance"},
    {"hans": "高光", "hant": "亮部", "priority": "P4", "notes": "highlights (photo)"},
    {"hans": "中止", "hant": "中止", "priority": "P4", "notes": "abort (same in TW)"},
    {"hans": "备注", "hant": "備註", "priority": "P4", "notes": "note/remark"},
    {"hans": "发送", "hant": "傳送", "priority": "P4", "notes": "send"},
    {"hans": "复制", "hant": "複製", "priority": "P4", "notes": "copy"},
    {"hans": "磁盘", "hant": "磁碟", "priority": "P4", "notes": "disk"},
    {"hans": "为你", "hant": "為你", "priority": "P4", "notes": "for you"},
    {"hans": "你的", "hant": "你的", "priority": "P4", "notes": "your (same)"},
    {"hans": "您", "hant": "您", "priority": "P4", "notes": "polite you (same)"},
    {"hans": "正在", "hant": "正在", "priority": "P4", "notes": "progressive (same)"},
    {"hans": "照片", "hant": "照片", "priority": "P4", "notes": "photo (same)"},
]

# Single-character simplified forms common in UI strings (TW variant).
CHAR_REPLACEMENTS: list[dict[str, str]] = [
    {"hans": "设", "hant": "設", "priority": "P0", "notes": "char: 设置/设计"},
    {"hans": "备", "hant": "備", "priority": "P0", "notes": "char: 备份/准备"},
    {"hans": "权", "hant": "權", "priority": "P0", "notes": "char: 权限"},
    {"hans": "隐", "hant": "隱", "priority": "P0", "notes": "char: 隐私/隐藏"},
    {"hans": "锁", "hant": "鎖", "priority": "P0", "notes": "char: 解锁/锁定"},
    {"hans": "认", "hant": "認", "priority": "P1", "notes": "char: 确认/认证"},
    {"hans": "选", "hant": "選", "priority": "P1", "notes": "char: 选择/选项"},
    {"hans": "项", "hant": "項", "priority": "P1", "notes": "char: 选项/项目"},
    {"hans": "启", "hant": "啟", "priority": "P1", "notes": "char: 启动/启用"},
    {"hans": "动", "hant": "動", "priority": "P1", "notes": "char: 启动/自动"},
    {"hans": "删", "hant": "刪", "priority": "P1", "notes": "char: 删除"},
    {"hans": "复", "hant": "復", "priority": "P1", "notes": "char: 恢复/复制"},
    {"hans": "储", "hant": "儲", "priority": "P1", "notes": "char: 存储/保存"},
    {"hans": "导", "hant": "匯", "priority": "P1", "notes": "char: 导入/导出 (phrase-level safer)"},
    {"hans": "览", "hant": "覽", "priority": "P3", "notes": "char: 浏览/预览"},
    {"hans": "网", "hant": "網", "priority": "P3", "notes": "char: 网络"},
    {"hans": "软", "hant": "軟", "priority": "P3", "notes": "char: 软件"},
    {"hans": "体", "hant": "體", "priority": "P3", "notes": "char: 软件/媒体"},
    {"hans": "讯", "hant": "訊", "priority": "P2", "notes": "char: 信息/音频"},
    {"hans": "频", "hant": "頻", "priority": "P2", "notes": "char: 视频/音频"},
    {"hans": "册", "hant": "冊", "priority": "P2", "notes": "char: 相册"},
    {"hans": "库", "hant": "庫", "priority": "P0", "notes": "char: 保险库"},
    {"hans": "险", "hant": "險", "priority": "P0", "notes": "char: 保险"},
    {"hans": "饵", "hant": "餌", "priority": "P0", "notes": "char: 诱饵"},
    {"hans": "验", "hant": "驗", "priority": "P0", "notes": "char: 验证"},
    {"hans": "码", "hant": "碼", "priority": "P0", "notes": "char: 密码/验证码"},
    {"hans": "钥", "hant": "鑰", "priority": "P0", "notes": "char: 密钥"},
    {"hans": "纹", "hant": "紋", "priority": "P0", "notes": "char: 指纹"},
    {"hans": "显", "hant": "顯", "priority": "P0", "notes": "char: 显示"},
    {"hans": "质", "hant": "質", "priority": "P3", "notes": "char: 质量"},
    {"hans": "语", "hant": "語", "priority": "P3", "notes": "char: 语言"},
    {"hans": "账", "hant": "帳", "priority": "P3", "notes": "char: 账户"},
    {"hans": "录", "hant": "錄", "priority": "P2", "notes": "char: 录制/登录"},
    {"hans": "载", "hant": "載", "priority": "P3", "notes": "char: 下载/加载"},
    {"hans": "连", "hant": "連", "priority": "P3", "notes": "char: 连接"},
    {"hans": "夹", "hant": "夾", "priority": "P3", "notes": "char: 文件夹"},
    {"hans": "务", "hant": "務", "priority": "P3", "notes": "char: 服务器/任务"},
    {"hans": "订", "hant": "訂", "priority": "P3", "notes": "char: 订阅"},
    {"hans": "购", "hant": "購", "priority": "P3", "notes": "char: 购买"},
    {"hans": "费", "hant": "費", "priority": "P3", "notes": "char: 免费"},
    {"hans": "试", "hant": "試", "priority": "P3", "notes": "char: 试用"},
    {"hans": "级", "hant": "級", "priority": "P3", "notes": "char: 升级"},
    {"hans": "装", "hant": "裝", "priority": "P3", "notes": "char: 安装/装置"},
    {"hans": "运", "hant": "運", "priority": "P3", "notes": "char: 运行"},
    {"hans": "暂", "hant": "暫", "priority": "P1", "notes": "char: 暂停"},
    {"hans": "滤", "hant": "濾", "priority": "P2", "notes": "char: 滤镜"},
    {"hans": "镜", "hant": "鏡", "priority": "P2", "notes": "char: 滤镜"},
    {"hans": "图", "hant": "圖", "priority": "P2", "notes": "char: 图片"},
    {"hans": "档", "hant": "檔", "priority": "P2", "notes": "char: 文件/档案"},
    {"hans": "关", "hant": "關", "priority": "P4", "notes": "char: 关于/关闭"},
    {"hans": "联", "hant": "聯", "priority": "P4", "notes": "char: 联系"},
    {"hans": "帮", "hant": "幫", "priority": "P4", "notes": "char: 帮助"},
    {"hans": "调", "hant": "調", "priority": "P4", "notes": "char: 调整/色调"},
    {"hans": "阴", "hant": "陰", "priority": "P4", "notes": "char: 阴影"},
    {"hans": "饱", "hant": "飽", "priority": "P4", "notes": "char: 饱和度"},
    {"hans": "泽", "hant": "澤", "priority": "P4", "notes": "char: 光泽"},
    {"hans": "辉", "hant": "輝", "priority": "P4", "notes": "char: 光泽"},
    {"hans": "对", "hant": "對", "priority": "P4", "notes": "char: 对比度"},
    {"hans": "编", "hant": "編", "priority": "P1", "notes": "char: 编辑"},
    {"hans": "续", "hant": "續", "priority": "P1", "notes": "char: 继续"},
    {"hans": "跃", "hant": "躍", "priority": "P1", "notes": "char: 跳过 (phrase safer)"},
]


@dataclass
class SuspectRow:
    line: int
    key: str
    zh_hans: str
    zh_hant: str
    markers: list[str] = field(default_factory=list)
    priority: str = "P5"


def marker_priority(markers: list[str]) -> str:
    for prio, terms in TERM_GROUPS.items():
        code = prio.split("_")[0]  # P0, P1, ...
        if any(m in terms for m in markers):
            return code
    return "P5"


def load_rows() -> list[dict[str, str]]:
    with MASTER_CSV.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def analyze(rows: list[dict[str, str]]) -> tuple[list[SuspectRow], list[SuspectRow], dict]:
    """Return (identical suspects, properly converted, stats)."""
    identical_suspects: list[SuspectRow] = []
    properly_converted: list[SuspectRow] = []
    stats = {
        "total_both_filled": 0,
        "identical": 0,
        "identical_with_markers": 0,
        "properly_different": 0,
        "marker_counts": Counter(),
    }

    for i, row in enumerate(rows, start=2):
        h = (row.get("zh-Hans") or "").strip()
        t = (row.get("zh-Hant") or "").strip()
        if not h or not t:
            continue
        stats["total_both_filled"] += 1

        if h != t:
            stats["properly_different"] += 1
            properly_converted.append(
                SuspectRow(line=i, key=row["key"], zh_hans=h, zh_hant=t)
            )
            continue

        stats["identical"] += 1
        found = [m for m in ALL_MARKERS if m in h]
        if not found:
            continue
        stats["identical_with_markers"] += 1
        for m in found:
            stats["marker_counts"][m] += 1
        identical_suspects.append(
            SuspectRow(
                line=i,
                key=row["key"],
                zh_hans=h,
                zh_hant=t,
                markers=found,
                priority=marker_priority(found),
            )
        )

    return identical_suspects, properly_converted, stats


def group_by_marker(suspects: list[SuspectRow]) -> dict[str, list[SuspectRow]]:
    grouped: dict[str, list[SuspectRow]] = defaultdict(list)
    for s in suspects:
        primary = max(s.markers, key=lambda m: ALL_MARKERS.index(m) if m in ALL_MARKERS else 999)
        grouped[primary].append(s)
    return grouped


def write_report(suspects: list[SuspectRow], properly: list[SuspectRow], stats: dict) -> None:
    by_priority: dict[str, list[SuspectRow]] = defaultdict(list)
    for s in suspects:
        by_priority[s.priority].append(s)

    marker_groups = group_by_marker(suspects)
    sorted_markers = sorted(
        marker_groups.keys(),
        key=lambda m: (-len(marker_groups[m]), -stats["marker_counts"][m]),
    )

    lines = [
        "# zh-Hant 繁体用语精修清单",
        "",
        f"> 生成时间：{datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M UTC')}",
        f"> 数据源：`data/translations/master.csv`（`zh-Hans` vs `zh-Hant` 列）",
        f"> 检测脚本：`scripts/audit_hant_refinement.py`",
        "",
        "## 摘要",
        "",
        "| 指标 | 数量 |",
        "|------|------|",
        f"| 两列均有值的 key | {stats['total_both_filled']} |",
        f"| **简繁完全相同** | **{stats['identical']}** |",
        f"| 其中含大陆高频术语（疑似机翻） | **{stats['identical_with_markers']}** |",
        f"| 简繁相同但无术语命中（品牌/符号等） | {stats['identical'] - stats['identical_with_markers']} |",
        f"| 已正确区分简繁 | {stats['properly_different']} |",
        "",
        "**结论：** 当前 `zh-Hant` 列几乎全部由 `zh-Hans` 原样复制，"
        "仅 `accessibilityHidePassword` / `accessibilityShowPassword` 两条已完成字形转换。"
        "需按优先级批量替换为台湾惯用繁体用语。",
        "",
        "## 优先级说明",
        "",
        "| 优先级 | 范围 | 原因 |",
        "|--------|------|------|",
        "| **P0** | 设置、备份、隐私、权限、解锁、保险库 | 安全与设置核心文案，用户信任敏感 |",
        "| **P1** | 确认、导入/导出、删除、恢复、选项、启动 | 主流程操作动词 |",
        "| **P2** | 视频、相册、音频、文件、重复、滤镜 | 媒体与保险库内容描述 |",
        "| **P3** | 应用、设备、网络、订阅、扫描、检测 | 系统与产品功能 |",
        "| **P4** | 关于、帮助、调整、亮度等编辑/杂项 | 次要 UI |",
        "",
        "## 高频疑似术语（按命中 key 数排序）",
        "",
        "| 术语 | 命中 key 数 | 建议繁体 | 优先级 |",
        "|------|-------------|----------|--------|",
    ]

    term_map = {t["hans"]: t for t in HANS_TO_HANT_TERMS}
    for m in sorted_markers[:30]:
        entry = term_map.get(m, {})
        hant = entry.get("hant", "（见修正表）")
        prio = entry.get("priority", marker_priority([m]))
        lines.append(f"| {m} | {len(marker_groups[m])} | {hant} | {prio} |")

    lines += ["", "---", ""]

    for prio in ["P0", "P1", "P2", "P3", "P4", "P5"]:
        items = sorted(by_priority.get(prio, []), key=lambda s: s.line)
        if not items:
            continue
        title = {
            "P0": "P0 — 安全与设置",
            "P1": "P1 — 核心流程",
            "P2": "P2 — 媒体与保险库",
            "P3": "P3 — 系统与产品",
            "P4": "P4 — 编辑与杂项",
            "P5": "P5 — 其他",
        }[prio]
        lines += [f"## {title}（{len(items)} 条）", ""]
        lines += ["| 行号 | key | zh-Hans (= zh-Hant) | 命中术语 |", "|------|-----|---------------------|----------|"]
        for s in items:
            preview = s.zh_hans.replace("\n", " ")
            if len(preview) > 72:
                preview = preview[:69] + "…"
            preview = preview.replace("|", "\\|")
            markers = "、".join(s.markers[:6])
            if len(s.markers) > 6:
                markers += f" +{len(s.markers)-6}"
            lines.append(f"| {s.line} | `{s.key}` | {preview} | {markers} |")
        lines += ["", "---", ""]

    if properly:
        lines += [
            "## 已正确区分简繁（参考样例）",
            "",
            "| 行号 | key | zh-Hans | zh-Hant |",
            "|------|-----|---------|---------|",
        ]
        for s in properly:
            lines.append(f"| {s.line} | `{s.key}` | {s.zh_hans} | {s.zh_hant} |")
        lines += ["", "---", ""]

    lines += [
        "## 批量修正",
        "",
        "1. 使用 `data/translations/hans_to_hant_terms.json`（或 `.csv`）",
        "2. **先替换长短语、再替换单字**（避免「导入」被拆成「匯入」→「匯入」错乱）",
        "3. 跑完后执行：",
        "",
        "```bash",
        "cd IOS",
        "python3 scripts/sync_localization_catalog.py --import-csv --export-csv",
        "python3 scripts/export_android_strings.py",
        "python3 scripts/audit_hant_refinement.py --write-report",
        "```",
        "",
        "> 注意：「应用」→ `App` 需按上下文人工复核；「恢复」在备份场景用「還原」。",
        "",
    ]

    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    REPORT_PATH.write_text("\n".join(lines) + "\n", encoding="utf-8")


def write_terms_files() -> None:
    # Phrase-level first (longest hans), then char-level.
    phrases = sorted(
        [t for t in HANS_TO_HANT_TERMS if len(t["hans"]) > 1],
        key=lambda t: (-len(t["hans"]), t["hans"]),
    )
    chars = sorted(CHAR_REPLACEMENTS, key=lambda t: t["hans"])

    payload = {
        "meta": {
            "locale_target": "zh-Hant",
            "region": "zh-TW",
            "description": "Simplified Chinese → Taiwan Traditional Chinese term map for batch regex replace",
            "apply_order": "phrases_first_then_chars",
            "generated_at": datetime.now(timezone.utc).isoformat(),
        },
        "phrases": phrases,
        "chars": chars,
    }

    TERMS_JSON.parent.mkdir(parents=True, exist_ok=True)
    TERMS_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    with TERMS_CSV.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["type", "hans", "hant", "priority", "notes"])
        w.writeheader()
        for t in phrases:
            w.writerow({"type": "phrase", **t})
        for t in chars:
            w.writerow({"type": "char", **t})


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit zh-Hant refinement gaps in master.csv")
    parser.add_argument("--write-report", action="store_true", help="Write TODO_REFINEMENT_HANT.md")
    parser.add_argument("--write-terms", action="store_true", help="Write hans_to_hant_terms.json/csv")
    args = parser.parse_args()

    rows = load_rows()
    suspects, properly, stats = analyze(rows)

    print(f"master.csv: {MASTER_CSV}")
    print(f"  both filled:        {stats['total_both_filled']}")
    print(f"  identical:          {stats['identical']}")
    print(f"  identical+markers:  {stats['identical_with_markers']} (suspected machine copy)")
    print(f"  properly different: {stats['properly_different']}")
    print("\nTop markers:")
    for m, c in stats["marker_counts"].most_common(15):
        print(f"  {m}: {c}")

    if args.write_terms or args.write_report:
        write_terms_files()
        print(f"\nWrote {TERMS_JSON}")
        print(f"Wrote {TERMS_CSV}")

    if args.write_report:
        write_report(suspects, properly, stats)
        print(f"Wrote {REPORT_PATH}")

    return 1 if stats["identical_with_markers"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
