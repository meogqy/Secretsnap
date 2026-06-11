// Public plans endpoint
import { get } from './client'
import type { PlansResponse } from './types'

export function fetchPlans() {
  return get<PlansResponse>('/plans')
}
