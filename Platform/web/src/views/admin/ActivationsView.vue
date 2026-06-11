<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useAuthStore } from '@/stores/auth'
import { post } from '@/api/client'

interface ActivationRow {
  id: number
  device_id: string
  code_hash: string
  tier: 'FREE' | 'MONTHLY' | 'YEARLY' | 'LIFETIME'
  started_at: string
  expires_at: string | null
  last_heartbeat_at: string | null
  revoked_at: string | null
}

const rows = ref<ActivationRow[]>([])
const loading = ref(false)
const auth = useAuthStore()

async function load() {
  loading.value = true
  try {
    const r = await post<{ count: number; activations: ActivationRow[] }>('/admin/activations', {
      admin_user: auth.username
    })
    rows.value = r.activations
  } catch {
    ElMessage.error('加载失败,接口可能尚未实现 (v1 阶段可忽略)')
    rows.value = []
  } finally {
    loading.value = false
  }
}
onMounted(load)

function fmt(s: string | null) {
  if (!s) return '-'
  return new Date(s).toLocaleString('zh-CN', { hour12: false })
}
</script>

<template>
  <div v-loading="loading">
    <header class="page-head">
      <h1>激活记录</h1>
      <el-button @click="load" :loading="loading">刷新</el-button>
    </header>
    <el-table :data="rows" stripe empty-text="v1 阶段激活记录查询端点尚未实现,可在「卡密列表」中按设备反查">
      <el-table-column prop="id" label="ID" width="80" />
      <el-table-column prop="device_id" label="设备 ID" min-width="180" />
      <el-table-column prop="tier" label="套餐" width="110">
        <template #default="{ row }">
          <el-tag size="small">{{ row.tier }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="开始" width="160">
        <template #default="{ row }">{{ fmt(row.started_at) }}</template>
      </el-table-column>
      <el-table-column label="到期" width="160">
        <template #default="{ row }">
          <span v-if="row.expires_at">{{ fmt(row.expires_at) }}</span>
          <el-tag v-else type="warning" size="small">终身</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="最后心跳" width="160">
        <template #default="{ row }">{{ fmt(row.last_heartbeat_at) }}</template>
      </el-table-column>
      <el-table-column label="状态" width="100">
        <template #default="{ row }">
          <el-tag v-if="row.revoked_at" type="danger" size="small">已吊销</el-tag>
          <el-tag v-else type="success" size="small">活跃</el-tag>
        </template>
      </el-table-column>
    </el-table>
  </div>
</template>

<style scoped lang="scss">
.page-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; }
.page-head h1 { font-size: 20px; margin: 0; font-weight: 700; }
</style>
