import { describe, expect, it } from 'vitest'
import { fmtYuan, shortHash, relTime } from '@/utils/format'

describe('utils/format', () => {
  it('fmtYuan', () => {
    expect(fmtYuan(9.9)).toBe('¥9.90')
    expect(fmtYuan(199)).toBe('¥199.00')
    expect(fmtYuan(null)).toBe('-')
  })

  it('shortHash', () => {
    const h = 'abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890'
    expect(shortHash(h, 8, 4)).toBe('abcdef12…7890')
    expect(shortHash('short')).toBe('short')
  })

  it('relTime just now', () => {
    const recent = new Date().toISOString()
    expect(relTime(recent)).toBe('刚刚')
  })

  it('relTime future minutes', () => {
    const future = new Date(Date.now() + 5 * 60_000).toISOString()
    expect(relTime(future)).toBe('5 分钟后')
  })
})
