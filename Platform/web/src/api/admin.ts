// Admin endpoints (HTTP Basic Auth handled by client.ts)
import { get, post } from './client'
import type {
  CodesListResponse,
  GenerateCodesRequest,
  GenerateCodesResponse,
  StatsResponse,
  Tier
} from './types'

export function fetchStats() {
  return get<StatsResponse>('/admin/stats')
}

export function fetchCodes(params: {
  tier?: Tier
  batch?: string
  is_active?: boolean
  limit?: number
  offset?: number
} = {}) {
  const q: Record<string, string> = {}
  if (params.tier) q.tier = params.tier
  if (params.batch) q.batch = params.batch
  if (params.is_active !== undefined) q.is_active = String(params.is_active)
  if (params.limit) q.limit = String(params.limit)
  if (params.offset) q.offset = String(params.offset)
  return get<CodesListResponse>('/admin/codes', { query: q })
}

export function generateCodes(body: GenerateCodesRequest) {
  return post<GenerateCodesResponse>('/admin/codes/generate', body)
}

export function revokeCode(codeHash: string) {
  return post<{ code_hash: string; revoked_at: string }>(
    `/admin/codes/${encodeURIComponent(codeHash)}/revoke`
  )
}
