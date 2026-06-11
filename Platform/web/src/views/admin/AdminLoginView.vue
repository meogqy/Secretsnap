<script setup lang="ts">
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage } from 'element-plus'
import { fetchStats } from '@/api/admin'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const route = useRoute()
const auth = useAuthStore()

const username = ref('')
const password = ref('')
const loading = ref(false)

async function onSubmit() {
  if (!username.value || !password.value) {
    ElMessage.warning('请填写用户名和密码')
    return
  }
  loading.value = true
  // Probe the server to validate the credentials before storing them.
  auth.login(username.value, password.value)
  try {
    await fetchStats()
    const target = (route.query.redirect as string) || '/admin'
    router.replace(target)
    ElMessage.success('登录成功')
  } catch (err) {
    auth.logout()
    ElMessage.error('登录失败: 用户名或密码错误')
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="login-page">
    <el-card class="login-card">
      <div class="brand">
        <img src="/favicon.svg" alt="" />
        <div>
          <h1>鲁班锁 · 管理后台</h1>
          <p>需要管理员账号</p>
        </div>
      </div>
      <el-form @submit.prevent="onSubmit" label-position="top">
        <el-form-item label="用户名">
          <el-input v-model="username" placeholder="admin" autofocus />
        </el-form-item>
        <el-form-item label="密码">
          <el-input v-model="password" type="password" show-password />
        </el-form-item>
        <el-button type="primary" :loading="loading" native-type="submit" class="submit">
          登录
        </el-button>
      </el-form>
      <p class="hint">登录会话仅保存在浏览器 sessionStorage,关闭标签页即失效。</p>
    </el-card>
  </div>
</template>

<style scoped lang="scss">
.login-page {
  min-height: 100vh; min-height: 100dvh;
  display: grid; place-items: center;
  padding: 20px;
}
.login-card {
  width: 100%; max-width: 380px;
  padding: 28px;
}
.brand { display: flex; align-items: center; gap: 12px; margin-bottom: 22px; }
.brand img { width: 40px; height: 40px; border-radius: 9px; }
.brand h1 { font-size: 17px; margin: 0; font-weight: 700; }
.brand p { margin: 2px 0 0; font-size: 12px; color: $color-muted; }
.submit { width: 100%; }
.hint { font-size: 11px; color: $color-dim; margin-top: 16px; text-align: center; }
</style>
