// HTTP client. Built on ofetch (smaller than axios, perfect for Vue).
// - Reads the admin Basic Auth from sessionStorage if present.
// - Auto-converts non-2xx to thrown errors with .data attached.

import { ofetch, type FetchOptions } from 'ofetch'

const baseURL: string = (import.meta.env.VITE_API_BASE as string) ?? '/api'

export interface ApiError extends Error {
  status: number
  data: unknown
  code?: string
}

let adminAuth: { username: string; password: string } | null = null

export function setAdminAuth(auth: { username: string; password: string } | null) {
  adminAuth = auth
  if (auth) {
    sessionStorage.setItem('luban_admin', btoa(`${auth.username}:${auth.password}`))
  } else {
    sessionStorage.removeItem('luban_admin')
  }
}

export function loadAdminAuth(): { username: string; password: string } | null {
  const raw = sessionStorage.getItem('luban_admin')
  if (!raw) return null
  try {
    const decoded = atob(raw)
    const i = decoded.indexOf(':')
    if (i < 0) return null
    return { username: decoded.slice(0, i), password: decoded.slice(i + 1) }
  } catch {
    return null
  }
}

const api = ofetch.create({
  baseURL,
  retry: 0,
  onRequest({ options }) {
    if (adminAuth) {
      const token = btoa(`${adminAuth.username}:${adminAuth.password}`)
      options.headers = { ...(options.headers ?? {}), Authorization: `Basic ${token}` }
    }
  },
  onResponseError({ response }) {
    // surface server-provided error body if any
    const err = new Error(
      `HTTP ${response.status}: ${response.statusText || 'request failed'}`
    ) as ApiError
    err.status = response.status
    err.data = response._data
    if (response._data && typeof response._data === 'object' && 'code' in response._data) {
      err.code = (response._data as { code?: string }).code
    }
    throw err
  }
})

export async function get<T>(url: string, opts?: FetchOptions): Promise<T> {
  return api<T>(url, { method: 'GET', ...opts })
}
export async function post<T>(url: string, body?: unknown, opts?: FetchOptions): Promise<T> {
  return api<T>(url, { method: 'POST', body, ...opts })
}
export async function del<T>(url: string, opts?: FetchOptions): Promise<T> {
  return api<T>(url, { method: 'DELETE', ...opts })
}
