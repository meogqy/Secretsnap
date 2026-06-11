<script setup lang="ts">
import { computed, onMounted } from 'vue'
import { storeToRefs } from 'pinia'
import { usePlansStore } from '@/stores/plans'
import WechatPayCard from './WechatPayCard.vue'
import ContactCard from './ContactCard.vue'

const plansStore = usePlansStore()
const { plans, freeQuota, loading } = storeToRefs(plansStore)

onMounted(() => plansStore.load())

// We don't render the FREE plan as a "buy" card; the price is ¥0.
const paidPlans = computed(() => plans.value.filter(p => p.id !== 'FREE'))
</script>

<template>
  <div class="page">
    <header class="topbar">
      <div class="topbar-row">
        <div class="brand">
          <img src="/favicon.svg" alt="Luban Lock" />
          <span>鲁班锁 <span class="sub">Luban Lock</span></span>
        </div>
        <nav>
          <a href="https://luban.meogqy.com/">← 回到产品页</a>
        </nav>
      </div>
    </header>

    <main class="wrap">
      <section class="hero">
        <h1>选择你的会员方案</h1>
        <p class="lead">
          鲁班锁是一款纯本地、零云端、开源的 Android 私人相册保险柜。<br />
          付费后即可解锁不限制照片数量的 AES-256 加密保险柜。
        </p>
        <div class="free-pill">
          🎁 免费版支持 <b>{{ freeQuota }}</b> 张照片 / 视频
        </div>
      </section>

      <el-skeleton v-if="loading" :rows="6" animated />

      <section v-else class="plans">
        <div v-for="p in paidPlans" :key="p.id" class="plan-card" :class="{ featured: p.id === 'LIFETIME' }">
          <div v-if="p.id === 'LIFETIME'" class="ribbon">最划算</div>
          <h2>{{ p.name_zh }}</h2>
          <div class="price">
            <span class="cur">¥</span>
            <span class="num">{{ p.price_cny }}</span>
            <span class="dur">/ {{ p.duration_days ? `${p.duration_days} 天` : '永久' }}</span>
          </div>
          <ul>
            <li v-for="(b, i) in p.benefits" :key="i">
              <el-icon><Check /></el-icon>{{ b }}
            </li>
          </ul>
          <WechatPayCard :tier="p.id" :price="p.price_cny" />
        </div>
      </section>

      <ContactCard />
    </main>

    <footer>
      © 2026 Luban Lock · 鲁班锁团队
    </footer>
  </div>
</template>

<style scoped lang="scss">
.page { min-height: 100vh; min-height: 100dvh; }

.topbar {
  position: sticky; top: 0; z-index: 30;
  padding: calc(10px + env(safe-area-inset-top, 0)) 18px 10px;
  backdrop-filter: saturate(140%) blur(18px);
  background: linear-gradient(180deg, rgba(15,13,26,.82) 0%, rgba(15,13,26,.55) 100%);
  border-bottom: 1px solid rgba(255,255,255,.05);
}
.topbar-row {
  max-width: 980px; margin: 0 auto;
  display: flex; align-items: center; justify-content: space-between; gap: 12px;
}
.brand { display: flex; align-items: center; gap: 10px; font-weight: 700; font-size: 15px; }
.brand img { width: 30px; height: 30px; border-radius: 7px; }
.brand .sub { color: $color-muted; font-weight: 500; font-size: 12px; margin-left: 2px; }
nav a { color: $color-muted; font-size: 13px; }
nav a:hover { color: $color-text; text-decoration: none; }

.wrap { max-width: 980px; margin: 0 auto; padding: 32px 18px 60px; }

.hero { text-align: center; margin: 20px 0 32px; }
.hero h1 { font-size: 32px; margin: 0 0 8px; font-weight: 800; letter-spacing: -.4px; }
@media (min-width: 720px) { .hero h1 { font-size: 40px; } }
.lead { color: $color-muted; font-size: 15px; line-height: 1.7; margin: 0 auto 16px; max-width: 580px; }
.free-pill {
  display: inline-block; padding: 6px 14px; font-size: 13px;
  background: rgba(149, 117, 205, .12);
  border: 1px solid rgba(149, 117, 205, .3);
  border-radius: 999px; color: $color-muted;
}
.free-pill b { color: $color-grad-3; font-weight: 600; }

.plans {
  display: grid; gap: 14px;
  grid-template-columns: 1fr;
  margin-bottom: 32px;
}
@media (min-width: 720px) {
  .plans { grid-template-columns: repeat(3, 1fr); gap: 16px; }
}

.plan-card {
  position: relative;
  background: $color-card;
  border: 1px solid $color-border;
  border-radius: 14px;
  padding: 24px 22px 22px;
  display: flex; flex-direction: column;
}
.plan-card.featured {
  border-color: rgba(149, 117, 205, .5);
  box-shadow: 0 12px 36px rgba(149, 117, 205, .25);
}
.ribbon {
  position: absolute; top: -10px; right: 16px;
  background: linear-gradient(135deg, $color-grad-1, $color-grad-2);
  color: #fff; font-size: 11px; font-weight: 600;
  padding: 4px 10px; border-radius: 6px; letter-spacing: .5px;
}
.plan-card h2 { font-size: 18px; margin: 0 0 12px; font-weight: 700; }
.price { display: flex; align-items: baseline; gap: 4px; margin-bottom: 14px; }
.price .cur { font-size: 16px; color: $color-muted; }
.price .num { font-size: 32px; font-weight: 800; }
.price .dur { color: $color-muted; font-size: 13px; margin-left: 2px; }
.plan-card ul { list-style: none; padding: 0; margin: 0 0 16px; font-size: 13.5px; color: $color-muted; line-height: 1.7; }
.plan-card li { display: flex; align-items: flex-start; gap: 6px; }
.plan-card li .el-icon { color: $color-success; margin-top: 4px; flex-shrink: 0; }

footer {
  text-align: center; padding: 24px 0;
  color: $color-muted; font-size: 12px;
  border-top: 1px solid $color-border;
}
</style>
