// Number / date / currency formatting helpers.

export function fmtDateTime(s: string | Date | null | undefined): string {
  if (!s) return '-'
  const d = typeof s === 'string' ? new Date(s) : s
  if (isNaN(d.getTime())) return '-'
  return d.toLocaleString('zh-CN', { hour12: false })
}

export function fmtDate(s: string | Date | null | undefined): string {
  if (!s) return '-'
  const d = typeof s === 'string' ? new Date(s) : s
  if (isNaN(d.getTime())) return '-'
  return d.toLocaleDateString('zh-CN')
}

export function fmtYuan(v: number | null | undefined): string {
  if (v === null || v === undefined) return '-'
  return `¥${v.toFixed(2)}`
}

export function relTime(s: string | Date | null | undefined): string {
  if (!s) return '-'
  const d = typeof s === 'string' ? new Date(s) : s
  const diff = Date.now() - d.getTime()
  if (diff < 0) {
    const ahead = -diff
    if (ahead < 60_000) return '即将'
    if (ahead < 3600_000) return `${Math.floor(ahead / 60_000)} 分钟后`
    if (ahead < 86400_000) return `${Math.floor(ahead / 3600_000)} 小时后`
    return `${Math.floor(ahead / 86400_000)} 天后`
  }
  if (diff < 60_000) return '刚刚'
  if (diff < 3600_000) return `${Math.floor(diff / 60_000)} 分钟前`
  if (diff < 86400_000) return `${Math.floor(diff / 3600_000)} 小时前`
  return `${Math.floor(diff / 86400_000)} 天前`
}

export function shortHash(h: string, head = 12, tail = 6): string {
  if (h.length <= head + tail + 1) return h
  return `${h.slice(0, head)}…${h.slice(-tail)}`
}
