<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { fetchCodes, revokeCode } from '@/api/admin'
import type { CodeRow, Tier } from '@/api/types'

const rows = ref<CodeRow[]>([])
const total = ref(0)
const loading = ref(false)

const filter = reactive<{ tier: Tier | ''; batch: string; is_active: '' | 'true' | 'false' }>({
  tier: '',
  batch: '',
  is_active: ''
})

async function load() {
  loading.value = true
  try {
    const r = await fetchCodes({
      tier: filter.tier || undefined,
      batch: filter.batch || undefined,
      is_active: filter.is_active === '' ? undefined : filter.is_active === 'true',
      limit: 200
    })
    rows.value = r.codes
    total.value = r.count
  } finally {
    loading.value = false
  }
}

onMounted(load)

function reset() {
  filter.tier = ''
  filter.batch = ''
  filter.is_active = ''
  load()
}

async function onRevoke(row: CodeRow) {
  try {
    await ElMessageBox.confirm(
      `确定要吊销这张 ${row.tier} 卡密?\n吊销后任何激活尝试都会失败。`,
      '吊销卡密',
      { type: 'warning', confirmButtonText: '吊销', cancelButtonText: '取消' }
    )
  } catch { return }
  await revokeCode(row.code_hash)
  ElMessage.success('已吊销')
  load()
}

function statusLabel(row: CodeRow) {
  if (row.revoked_at) return '已吊销'
  if (row.consumed_at) return '已激活'
  return '未使用'
}
function statusType(row: CodeRow) {
  if (row.revoked_at) return 'danger'
  if (row.consumed_at) return 'success'
  return 'info'
}
function fmt(s: string | null) {
  if (!s) return '-'
  return new Date(s).toLocaleString('zh-CN', { hour12: false })
}
</script>

<template>
  <div v-loading="loading">
    <header class="page-head">
      <h1>卡密列表 (前 200 条)</h1>
    </header>

    <el-card class="filter">
      <el-form :inline="true" @submit.prevent="load">
        <el-form-item label="套餐">
          <el-select v-model="filter.tier" clearable placeholder="全部" style="width: 140px">
            <el-option label="月度" value="MONTHLY" />
            <el-option label="年度" value="YEARLY" />
            <el-option label="终身" value="LIFETIME" />
          </el-select>
        </el-form-item>
        <el-form-item label="批次">
          <el-input v-model="filter.batch" placeholder="2026-Q3-promo" clearable />
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="filter.is_active" clearable placeholder="全部" style="width: 140px">
            <el-option label="未使用" value="true" />
            <el-option label="已用/已吊销" value="false" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <el-table :data="rows" stripe style="margin-top: 14px;" empty-text="没有匹配的卡密">
      <el-table-column label="套餐" width="110">
        <template #default="{ row }">
          <el-tag :type="row.tier === 'LIFETIME' ? 'warning' : (row.tier === 'YEARLY' ? 'success' : 'primary')" size="small">
            {{ row.tier }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="batch" label="批次" width="160" />
      <el-table-column label="状态" width="110">
        <template #default="{ row }">
          <el-tag :type="statusType(row)" size="small">{{ statusLabel(row) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="Hash" min-width="220">
        <template #default="{ row }">
          <code class="hash">{{ row.code_hash }}</code>
        </template>
      </el-table-column>
      <el-table-column label="创建" width="140">
        <template #default="{ row }">{{ fmt(row.issued_at) }}</template>
      </el-table-column>
      <el-table-column label="激活" width="140">
        <template #default="{ row }">{{ fmt(row.consumed_at) }}</template>
      </el-table-column>
      <el-table-column label="设备" min-width="160">
        <template #default="{ row }">{{ row.consumed_by_device || '-' }}</template>
      </el-table-column>
      <el-table-column label="操作" width="100" fixed="right">
        <template #default="{ row }">
          <el-button v-if="!row.revoked_at" size="small" type="danger" link @click="onRevoke(row)">
            吊销
          </el-button>
        </template>
      </el-table-column>
    </el-table>

    <p class="hint">共 {{ total }} 条 · 仅展示最近 200 条;更多请用 API 端点</p>
  </div>
</template>

<style scoped lang="scss">
.page-head { margin-bottom: 18px; }
.page-head h1 { font-size: 20px; margin: 0; font-weight: 700; }
.filter { padding: 16px; }
.hash { font-family: ui-monospace, Menlo, monospace; font-size: 11.5px; color: $color-muted; }
.hint { font-size: 12px; color: $color-dim; margin-top: 12px; }
</style>
