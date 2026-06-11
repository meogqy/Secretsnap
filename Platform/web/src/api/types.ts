// TypeScript types mirroring the FastAPI Pydantic schemas.
// Keep in sync with luban_api/schemas/*.py

export type Tier = 'FREE' | 'MONTHLY' | 'YEARLY' | 'LIFETIME'

export interface Plan {
  id: Tier
  name_zh: string
  name_en: string
  price_cny: number
  duration_days: number | null      // null = lifetime
  storage_quota: number | null      // null = unlimited
  benefits: string[]
  sort_order: number
}

export interface PlansResponse {
  plans: Plan[]
  free_tier_quota: number
  server_time: string                // ISO 8601
}

export interface ActivateRequest {
  code: string
  device_id: string
}

export interface ActivateResponse {
  tier: Tier
  started_at: string
  expires_at: string | null
  signature: string
  server_time: string
  grace_until: string
}

export interface HeartbeatRequest {
  device_id: string
  tier: Tier
  expires_at: string | null
  signature: string
}

export interface HeartbeatResponse {
  valid: boolean
  reason: string | null
  tier: Tier | null
  expires_at: string | null
  grace_until: string | null
  server_time: string
}

// ── Admin ──
export interface CodeRow {
  code_hash: string
  tier: Tier
  batch: string | null
  issued_at: string
  consumed_at: string | null
  consumed_by_device: string | null
  revoked_at: string | null
}

export interface CodesListResponse {
  count: number
  codes: CodeRow[]
}

export interface GenerateCodesRequest {
  tier: Exclude<Tier, 'FREE'>
  count: number
  batch?: string
  note?: string
}

export interface GenerateCodesResponse {
  count: number
  codes: string[]                   // plain codes (admin only)
  tier: Tier
  generated_at: string
}

export interface StatsResponse {
  codes_total: number
  codes_consumed: number
  codes_revoked: number
  codes_unused: number
  activations_active: number
}

export interface ErrorResponse {
  error?: string
  detail?: string
  code?: string
}
