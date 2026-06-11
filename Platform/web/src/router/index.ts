import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    redirect: '/pricing'
  },
  {
    path: '/pricing',
    name: 'pricing',
    component: () => import('@/views/pricing/PricingView.vue'),
    meta: { title: '会员套餐' }
  },
  {
    path: '/admin/login',
    name: 'admin-login',
    component: () => import('@/views/admin/AdminLoginView.vue'),
    meta: { title: '管理员登录' }
  },
  {
    path: '/admin',
    component: () => import('@/views/admin/AdminLayout.vue'),
    meta: { requiresAuth: true },
    children: [
      {
        path: '',
        name: 'admin-dashboard',
        component: () => import('@/views/admin/DashboardView.vue'),
        meta: { title: '仪表盘' }
      },
      {
        path: 'codes',
        name: 'admin-codes',
        component: () => import('@/views/admin/CodesListView.vue'),
        meta: { title: '卡密列表' }
      },
      {
        path: 'generate',
        name: 'admin-codes-generate',
        component: () => import('@/views/admin/CodesGenerateView.vue'),
        meta: { title: '生成卡密' }
      },
      {
        path: 'activations',
        name: 'admin-activations',
        component: () => import('@/views/admin/ActivationsView.vue'),
        meta: { title: '激活记录' }
      }
    ]
  },
  {
    path: '/:pathMatch(.*)*',
    name: 'not-found',
    component: () => import('@/views/NotFoundView.vue'),
    meta: { title: '页面未找到' }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() {
    return { top: 0 }
  }
})

router.beforeEach((to) => {
  if (to.meta.requiresAuth) {
    const auth = useAuthStore()
    if (!auth.isAuthenticated) {
      return { name: 'admin-login', query: { redirect: to.fullPath } }
    }
  }
})

router.afterEach((to) => {
  const title = (to.meta.title as string) || ''
  document.title = title ? `${title} · 鲁班锁平台` : '鲁班锁平台'
})

// Side-effect import for the auth store (used in the guard above).
import { useAuthStore } from '@/stores/auth'

export default router
