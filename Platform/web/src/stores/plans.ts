// Plans catalogue cache. Refreshed on demand.
import { defineStore } from 'pinia'
import { ref } from 'vue'
import { fetchPlans } from '@/api/plans'
import type { Plan } from '@/api/types'

export const usePlansStore = defineStore('plans', () => {
  const plans = ref<Plan[]>([])
  const freeQuota = ref<number>(10)
  const loaded = ref(false)
  const loading = ref(false)

  async function load(force = false) {
    if (loaded.value && !force) return
    loading.value = true
    try {
      const r = await fetchPlans()
      plans.value = r.plans
      freeQuota.value = r.free_tier_quota
      loaded.value = true
    } finally {
      loading.value = false
    }
  }

  return { plans, freeQuota, loaded, loading, load }
})
