<script setup lang="ts">
import { reactive, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { Clipboard } from '@/utils/clipboard'
import { generateCodes } from '@/api/admin'
import type { GenerateCodesResponse, Tier } from '@/api/types'

const form = reactive<{
  tier: Exclude<Tier, 'FREE'>
  count: number
  batch: string
  note: string
}>({
  tier: 'MONTHLY',
  count: 10,
  batch: '',
  note: ''
})

const loading = ref(false)
const result = ref<GenerateCodesResponse | null>(null)

async function onSubmit() {
  if (form.count < 1 || form.count > 1000) {
    ElMessage.warning('数量必须在 1 - 1000 之间')
    return
  }
  loading.value = true
  try {
    result.value = await generateCodes({
      tier: form.tier,
      count: form.count,
      batch: form.batch || undefined,
      note: form.note || undefined
    })
    ElMessage.success(`已生成 ${result.value.count} 张卡密`)
  } catch (e) {
    ElMessage.error((e as Error).message)
  } finally {
    loading.value = false
  }
}

async function copyAll() {
  if (!result.value) return
  await Clipboard.write(result.value.codes.join('\n'))
  ElMessage.success(`已复制 ${result.value.count} 张卡密`)
}

function download() {
  if (!result.value) return
  const blob = new Blob([result.value.codes.join('\n')], { type: 'text/plain' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = `luban-${result.value.tier}-${Date.now()}.txt`
  a.click()
  URL.revokeObjectURL(url)
}
</script>

<template>
  <div>
    <header class="page-head">
      <h1>生成新卡密</h1>
    </header>

    <el-card class="form-card">
      <el-form :model="form" label-position="top" @submit.prevent="onSubmit">
        <el-form-item label="套餐" required>
          <el-radio-group v-model="form.tier">
            <el-radio-button value="MONTHLY">月度 (¥9.9)</el-radio-button>
            <el-radio-button value="YEARLY">年度 (¥99)</el-radio-button>
            <el-radio-button value="LIFETIME">终身 (¥199)</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="数量" required>
          <el-input-number v-model="form.count" :min="1" :max="1000" :step="1" />
          <span class="hint">1 - 1000</span>
        </el-form-item>
        <el-form-item label="批次 (可选)">
          <el-input v-model="form.batch" placeholder="e.g. 2026-Q3-promo" />
        </el-form-item>
        <el-form-item label="备注 (可选)">
          <el-input v-model="form.note" placeholder="仅自己可见" />
        </el-form-item>
        <el-button type="primary" native-type="submit" :loading="loading">生成</el-button>
      </el-form>
    </el-card>

    <el-card v-if="result" class="result-card">
      <h3>已生成 {{ result.count }} 张 {{ result.tier }} 卡密</h3>
      <p class="warn">⚠️ 请立即保存下方卡密,刷新页面后将无法再次查看明文!</p>
      <pre class="codes">{{ result.codes.join('\n') }}</pre>
      <div class="actions">
        <el-button type="primary" @click="copyAll">复制全部</el-button>
        <el-button @click="download">下载为 .txt</el-button>
      </div>
    </el-card>
  </div>
</template>

<style scoped lang="scss">
.page-head { margin-bottom: 18px; }
.page-head h1 { font-size: 20px; margin: 0; font-weight: 700; }
.form-card { padding: 22px 22px 6px; }
.hint { color: $color-muted; font-size: 12px; margin-left: 10px; }
.result-card { margin-top: 18px; padding: 18px; }
.result-card h3 { margin: 0 0 6px; font-size: 15px; font-weight: 700; }
.warn { color: $color-warning; font-size: 12.5px; margin: 0 0 12px; }
.codes {
  background: rgba(0,0,0,.25); border: 1px solid $color-border;
  border-radius: 8px; padding: 14px;
  font-family: ui-monospace, Menlo, monospace; font-size: 12.5px; line-height: 1.6;
  max-height: 320px; overflow: auto; color: $color-grad-3;
  white-space: pre; word-break: break-all;
}
.actions { margin-top: 12px; display: flex; gap: 8px; }
</style>
