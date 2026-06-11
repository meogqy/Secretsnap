<script setup lang="ts">
// Contact / FAQ card shown under the plans grid.
const faqs = [
  {
    q: '我付款后多久能拿到卡密?',
    a: '客服 5 分钟内响应,工作时间 (9:00-22:00) 通常秒回,非工作时间 30 分钟内。'
  },
  {
    q: '卡密可以在多个设备上使用吗?',
    a: '一张卡密默认绑定一台设备。更换设备请先在旧设备「设置 - 会员」里注销。'
  },
  {
    q: '会员到期后我之前的照片会怎样?',
    a: '会员到期后,您导入的照片仍然可以查看、解锁、删除,只是不能继续导入新照片。'
  },
  {
    q: '支持退款吗?',
    a: '卡密激活前 7 天内支持全额退款,激活后不支持退款。如有问题请联系客服协商。'
  }
]
</script>

<template>
  <section class="contact">
    <h2>常见问题</h2>
    <el-collapse>
      <el-collapse-item v-for="(f, i) in faqs" :key="i" :title="f.q">
        {{ f.a }}
      </el-collapse-item>
    </el-collapse>

    <div class="contact-row">
      <div class="contact-item">
        <span class="lbl">客服微信</span>
        <span class="val">luban_lock_buyer</span>
      </div>
      <div class="contact-item">
        <span class="lbl">客服邮箱</span>
        <span class="val">contact@luban.meogqy.com</span>
      </div>
      <div class="contact-item">
        <span class="lbl">服务时间</span>
        <span class="val">9:00 - 22:00 (UTC+8)</span>
      </div>
    </div>
  </section>
</template>

<style scoped lang="scss">
.contact { margin-top: 28px; }
h2 { font-size: 20px; margin: 0 0 14px; font-weight: 700; }
.contact-row {
  display: flex; flex-wrap: wrap; gap: 16px;
  margin-top: 18px; padding: 16px;
  background: $color-card; border: 1px solid $color-border; border-radius: 12px;
}
.contact-item { display: flex; flex-direction: column; gap: 2px; min-width: 160px; }
.lbl { font-size: 11px; color: $color-muted; text-transform: uppercase; letter-spacing: .05em; }
.val { font-size: 14px; font-weight: 600; }
</style>
