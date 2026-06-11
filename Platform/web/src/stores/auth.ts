// Admin auth state. Persists to sessionStorage; cleared on tab close.
import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { loadAdminAuth, setAdminAuth } from '@/api/client'

export const useAuthStore = defineStore('auth', () => {
  const initial = loadAdminAuth()
  const username = ref<string | null>(initial?.username ?? null)
  const password = ref<string | null>(initial?.password ?? null)

  const isAuthenticated = computed(() => username.value !== null && password.value !== null)

  function login(user: string, pwd: string) {
    username.value = user
    password.value = pwd
    setAdminAuth({ username: user, password: pwd })
  }

  function logout() {
    username.value = null
    password.value = null
    setAdminAuth(null)
  }

  return { username, isAuthenticated, login, logout }
})
