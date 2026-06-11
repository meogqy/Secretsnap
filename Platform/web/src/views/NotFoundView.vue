<script setup lang="ts">
import { useRouter } from 'vue-router'
const router = useRouter()
</script>

<template>
  <div class="nf">
    <h1>404</h1>
    <p>页面未找到</p>
    <el-button @click="router.push('/')">回到首页</el-button>
  </div>
</template>

<style scoped lang="scss">
.nf { min-height: 100vh; display: grid; place-items: center; text-align: center; }
.nf h1 { font-size: 64px; margin: 0; font-weight: 900; }
.nf p { color: $color-muted; margin: 4px 0 20px; }
</style>
