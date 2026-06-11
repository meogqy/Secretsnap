<script setup lang="ts">
import { ref } from 'vue'
import Clipboard from 'clipboard'
import { ElMessage } from 'element-plus'
import type { Tier } from '@/api/types'

const props = defineProps<{
  tier: Exclude<Tier, 'FREE'>
  price: number
}>()

// Per-tier WeChat pay collection QR codes.
// In v1 the shop owner (you) collects money into your own WeChat
// wallet; in v2 we'll plug a payment-gateway callback that
// auto-issues the activation code.
const qrSrc: Record<Exclude<Tier, 'FREE'>, string> = {
  MONTHLY: '/img/qr-monthly.png',
  YEARLY:  '/img/qr-yearly.png',
  LIFETIME:'/img/qr-lifetime.png'
}
const contactHint: Record<Exclude<Tier, 'FREE'>, string> = {
  MONTHLY: '9.9 月度会员',
  YEARLY:  '99 年度会员',
  LIFETIME:'199 终身会员'
}

const copied = ref(false)
async function copyContact() {
  const cb = new Clipboard('.copy-btn', {
    text: () => 'luban_lock_buyer'
  })
  cb.on('success', () => {
    copied.value = true
    ElMessage.success('微信号已复制: luban_lock_buyer')
    setTimeout(() => { copied.value = false; cb.destroy() }, 2000)
  })
  cb.on('error', () => {
    ElMessage.warning('复制失败,请长按选择复制')
    cb.destroy()
  })
  // trigger
  document.querySelector<HTMLElement>('.copy-btn')?.click()
}
</script>

<template>
  <div class="wechat-card">
    <div class="qr">
      <img :src="qrSrc[props.tier]" :alt="`${contactHint[props.tier]} 收款码`" />
    </div>
    <div class="info">
      <p class="step-title">📱 微信扫码付款</p>
      <p class="step-body">¥{{ props.price }} · {{ contactHint[props.tier] }}</p>
      <p class="step-hint">付款后请添加客服微信,发送「{{ contactHint[props.tier] }} + 付款截图」,客服会在 5 分钟内发放卡密。</p>
      <el-button class="copy-btn" type="primary" size="small">
        复制客服微信: luban_lock_buyer
      </el-button>
    </div>
  </div>
</template>

<style scoped lang="scss">
.wechat-card {
  margin-top: auto;
  padding-top: 14px;
  border-top: 1px dashed $color-border-2;
  display: flex; gap: 14px; align-items: center;
}
.qr {
  flex: 0 0 110px;
  background: #fff;
  padding: 6px;
  border-radius: 8px;
}
.qr img { width: 100%; display: block; border-radius: 4px; }
.info { flex: 1; min-width: 0; font-size: 12.5px; }
.step-title { font-weight: 600; color: $color-text; margin: 0 0 4px; }
.step-body { color: $color-grad-3; font-weight: 600; margin: 0 0 4px; }
.step-hint { color: $color-muted; margin: 0 0 8px; line-height: 1.5; font-size: 12px; }
.copy-btn { width: 100%; }
</style>
