<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { fetchStats } from '@/api/admin'
import type { StatsResponse } from '@/api/types'
import VChart from 'vue-echarts'
import { use } from 'echarts/core'
import { CanvasRenderer } from 'echarts/renderers'
import { PieChart, BarChart } from 'echarts/charts'
import {
  TitleComponent, TooltipComponent, LegendComponent, GridComponent
} from 'echarts/components'

use([CanvasRenderer, PieChart, BarChart, TitleComponent, TooltipComponent, LegendComponent, GridComponent])

const stats = ref<StatsResponse | null>(null)
const loading = ref(false)
async function load() {
  loading.value = true
  try { stats.value = await fetchStats() }
  finally { loading.value = false }
}
onMounted(load)

const pieOption = (s: StatsResponse) => ({
  backgroundColor: 'transparent',
  tooltip: { trigger: 'item' },
  legend: { textStyle: { color: '#B0A8C0' }, bottom: 0 },
  series: [{
    type: 'pie',
    radius: ['45%', '70%'],
    label: { color: '#ECE6F4' },
    data: [
      { name: '未使用', value: s.codes_unused, itemStyle: { color: '#6750A4' } },
      { name: '已激活', value: s.codes_consumed, itemStyle: { color: '#9575CD' } },
      { name: '已吊销', value: s.codes_revoked, itemStyle: { color: '#e57373' } }
    ]
  }]
})

const barOption = (s: StatsResponse) => ({
  backgroundColor: 'transparent',
  tooltip: { trigger: 'axis' },
  grid: { left: 50, right: 16, top: 20, bottom: 30 },
  xAxis: {
    type: 'category',
    data: ['未使用', '已激活', '已吊销', '活跃会员'],
    axisLine: { lineStyle: { color: 'rgba(255,255,255,.15)' } },
    axisLabel: { color: '#B0A8C0' }
  },
  yAxis: {
    type: 'value',
    splitLine: { lineStyle: { color: 'rgba(255,255,255,.06)' } },
    axisLabel: { color: '#B0A8C0' }
  },
  series: [{
    type: 'bar',
    data: [s.codes_unused, s.codes_consumed, s.codes_revoked, s.activations_active],
    itemStyle: { color: '#6750A4', borderRadius: [4, 4, 0, 0] },
    barWidth: 36
  }]
})
</script>

<template>
  <div v-loading="loading">
    <header class="page-head">
      <h1>仪表盘</h1>
      <el-button @click="load" :loading="loading">刷新</el-button>
    </header>

    <div v-if="stats" class="stats">
      <el-card class="stat-card">
        <div class="v">{{ stats.codes_total }}</div>
        <div class="l">卡密总数</div>
      </el-card>
      <el-card class="stat-card">
        <div class="v">{{ stats.codes_unused }}</div>
        <div class="l">未使用</div>
      </el-card>
      <el-card class="stat-card">
        <div class="v">{{ stats.codes_consumed }}</div>
        <div class="l">已激活</div>
      </el-card>
      <el-card class="stat-card">
        <div class="v">{{ stats.activations_active }}</div>
        <div class="l">活跃会员</div>
      </el-card>
    </div>

    <div v-if="stats" class="charts">
      <el-card class="chart-card">
        <h3>卡密状态分布</h3>
        <v-chart :option="pieOption(stats)" autoresize style="height: 280px;" />
      </el-card>
      <el-card class="chart-card">
        <h3>关键指标</h3>
        <v-chart :option="barOption(stats)" autoresize style="height: 280px;" />
      </el-card>
    </div>
  </div>
</template>

<style scoped lang="scss">
.page-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px; }
.page-head h1 { font-size: 20px; margin: 0; font-weight: 700; }

.stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 14px; margin-bottom: 18px; }
.stat-card { padding: 18px 16px; }
.stat-card .v { font-size: 28px; font-weight: 800; color: $color-grad-3; line-height: 1.1; }
.stat-card .l { font-size: 12px; color: $color-muted; margin-top: 4px; text-transform: uppercase; letter-spacing: .04em; }

.charts { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
@media (max-width: 760px) { .charts { grid-template-columns: 1fr; } }
.chart-card h3 { font-size: 14px; margin: 0 0 12px; font-weight: 600; }
</style>
