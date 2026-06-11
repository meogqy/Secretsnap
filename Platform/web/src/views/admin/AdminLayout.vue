<script setup lang="ts">
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

const activeMenu = computed(() => route.path)

function logout() {
  auth.logout()
  router.replace('/admin/login')
}
</script>

<template>
  <el-container class="admin-shell">
    <el-aside width="220px" class="sider">
      <div class="brand">
        <img src="/favicon.svg" alt="" />
        <div>
          <div class="t1">鲁班锁</div>
          <div class="t2">管理后台</div>
        </div>
      </div>
      <el-menu
        :default-active="activeMenu"
        router
        class="menu"
        background-color="transparent"
        text-color="#B0A8C0"
        active-text-color="#ffffff"
      >
        <el-menu-item index="/admin">
          <el-icon><Odometer /></el-icon>
          <span>仪表盘</span>
        </el-menu-item>
        <el-menu-item index="/admin/codes">
          <el-icon><Key /></el-icon>
          <span>卡密列表</span>
        </el-menu-item>
        <el-menu-item index="/admin/generate">
          <el-icon><Plus /></el-icon>
          <span>生成卡密</span>
        </el-menu-item>
        <el-menu-item index="/admin/activations">
          <el-icon><List /></el-icon>
          <span>激活记录</span>
        </el-menu-item>
      </el-menu>
    </el-aside>

    <el-container>
      <el-header class="header">
        <span class="page-title">{{ route.meta.title || '' }}</span>
        <el-dropdown @command="(c: string) => c === 'logout' && logout()">
          <span class="user">
            <el-icon><UserFilled /></el-icon>
            {{ auth.username }} <el-icon><ArrowDown /></el-icon>
          </span>
          <template #dropdown>
            <el-dropdown-menu>
              <el-dropdown-item command="logout">退出登录</el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </el-header>
      <el-main class="main">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<style scoped lang="scss">
.admin-shell { min-height: 100vh; min-height: 100dvh; }
.sider {
  background: $color-card;
  border-right: 1px solid $color-border;
  padding: 16px 0;
  display: flex; flex-direction: column;
}
.brand { display: flex; align-items: center; gap: 10px; padding: 0 18px 16px; border-bottom: 1px solid $color-border; }
.brand img { width: 30px; height: 30px; border-radius: 7px; }
.t1 { font-weight: 700; font-size: 14px; }
.t2 { color: $color-muted; font-size: 11px; }
.menu { flex: 1; border: 0; padding-top: 10px; }

.header {
  display: flex; align-items: center; justify-content: space-between;
  background: $color-card; border-bottom: 1px solid $color-border);
  border-bottom: 1px solid $color-border;
  padding: 0 20px;
}
.page-title { font-weight: 600; font-size: 15px; }
.user { display: inline-flex; align-items: center; gap: 6px; cursor: pointer; font-size: 13px; }

.main { padding: 22px; }
</style>
