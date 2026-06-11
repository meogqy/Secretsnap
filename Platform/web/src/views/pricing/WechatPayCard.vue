<script setup lang="ts">
import type { Tier } from '@/api/types'

const props = defineProps<{
  tier: Tier
  price: number
}>()

// Per-tier WeChat pay collection QR codes.
// In v1 the shop owner (you) collects money into your own WeChat
// wallet; in v2 we'll plug a payment-gateway callback that
// auto-issues the activation code.
const paidTiers = ['MONTHLY', 'YEARLY', 'LIFETIME'] as const
type PaidTier = (typeof paidTiers)[number]

const qrSrc: Record<PaidTier, string> = {
  MONTHLY: '/img/qr-monthly.png',
  YEARLY: '/img/qr-yearly.png',
  LIFETIME: '/img/qr-lifetime.png',
}
const contactHint: Record<PaidTier, string> = {
  MONTHLY: '9.9 月度会员',
  YEARLY: '99 年度会员',
  LIFETIME: '199 终身会员',
}
</script>

<template>
  <!-- Free tier has no payment card -->
  <div v-if="props.tier !== 'FREE'" class="wechat-card">
    <div class="qr">
      <img :src="qrSrc[props.tier as PaidTier]" :alt="`${contactHint[props.tier as PaidTier]} 收款码`" />
    </div>
    <div class="info">
      <p class="step-title">📱 微信扫码付款</p>
      <p class="step-body">¥{{ props.price }} · {{ contactHint[props.tier as PaidTier] }}</p>
      <p class="step-hint">付款后请添加客服微信,发送「{{ contactHint[props.tier as PaidTier] }} + 付款截图」,客服会在 5 分钟内发放卡密。</p>
      <p class="contact">客服微信: <code>luban_lock_buyer</code></p>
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
.contact { color: $color-muted; font-size: 12px; margin: 0; }
.contact code {
  background: $color-card;
  padding: 1px 6px;
  border-radius: 3px;
  color: $color-text;
}
</style>
