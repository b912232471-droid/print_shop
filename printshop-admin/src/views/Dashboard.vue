<template>
  <div class="dashboard fade-slide-in">
    <!-- 统计卡片 -->
    <el-row :gutter="isMobile ? 12 : 20" class="stats-row">
      <el-col :span="isMobile ? 12 : 6" v-for="(stat, index) in statsCards" :key="stat.label">
        <!-- 【动画部分】卡片延迟阶梯入场 + 悬浮浮动 -->
        <div
          class="modern-stat-card glass-panel"
          :class="stat.color"
          @click="stat.action"
          :style="{ animationDelay: `${index * 0.08}s` }"
        >
          <div class="stat-content">
            <div class="stat-number">{{ stat.value }}</div>
            <div class="stat-label">{{ stat.label }}</div>
          </div>
          <!-- 【UI美化部分】柔光圆形装饰 -->
          <div class="stat-deco"></div>
        </div>
      </el-col>
    </el-row>

    <!-- 最近订单 -->
    <div class="recent-section glass-panel slide-up-in">
      <div class="section-header">
        <h3>最近订单</h3>
        <!-- 【UI美化部分】圆角渐变按钮 -->
        <el-button class="view-all-btn" type="primary" size="small" @click="goToOrders" round>
          查看全部
        </el-button>
      </div>

      <!-- 桌面表格 -->
      <!-- 【UI美化部分】去边框软卡表格，保持数据绑定不变 -->
      <el-table
        v-if="!isMobile"
        :data="recentOrders"
        style="margin-top: 16px"
        class="modern-table"
        :header-cell-style="{background:'#f9fafb', color:'#4b5563', fontWeight:'600', borderBottom:'1px solid #f3f4f6'}"
      >
        <el-table-column prop="queueNumber" label="订单号" width="150" />
        <el-table-column prop="serviceName" label="服务" min-width="150" />
        <el-table-column prop="totalPrice" label="金额" width="120">
          <template #default="{ row }">
            <span class="price">￥{{ row.totalPrice }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="orderStatus" label="状态" width="120">
          <template #default="{ row }">
            <el-tag :type="getStatusType(row.orderStatus)" class="modern-tag" effect="light" round>
              {{ getStatusText(row.orderStatus) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="120">
          <template #default="{ row }">
            <el-button class="action-text-btn" type="primary" link size="small" @click="viewOrder(row.id)">
              查看详情
            </el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 移动端列表 -->
      <div v-if="isMobile" class="mobile-recent-list">
        <div
          v-for="(order, index) in recentOrders"
          :key="order.id"
          class="recent-item modern-list-item"
          @click="viewOrder(order.id)"
          :style="{ animationDelay: `${0.25 + index * 0.07}s` }"
        >
          <div class="recent-row">
            <span class="recent-num">{{ order.queueNumber }}</span>
            <el-tag :type="getStatusType(order.orderStatus)" size="small" class="modern-tag" effect="light" round>
              {{ getStatusText(order.orderStatus) }}
            </el-tag>
          </div>
          <div class="recent-row">
            <span class="recent-service">{{ order.serviceName }}</span>
            <span class="recent-price">￥{{ order.totalPrice }}</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { orderApi } from '@/api'

const props = defineProps({
  isMobile: {
    type: Boolean,
    default: false
  }
})

const router = useRouter()

const stats = ref({
  totalOrders: 0,
  completedOrders: 0,
  pendingOrders: 0,
  totalIncome: 0
})

const recentOrders = ref([])

const statsCards = computed(() => [
  {
    label: '总订单',
    value: stats.value.totalOrders,
    color: 'purple',
    action: () => router.push('/orders')
  },
  {
    label: '已完成',
    value: stats.value.completedOrders,
    color: 'green',
    action: () => router.push({ path: '/orders', query: { status: 3 } })
  },
  {
    label: '待处理',
    value: stats.value.pendingOrders,
    color: 'yellow',
    action: () => router.push({ path: '/orders', query: { status: 0 } })
  },
  {
    label: '总收入',
    value: '￥' + stats.value.totalIncome,
    color: 'pink',
    action: () => router.push('/orders')
  }
])

const getStatusText = (status) => {
  const map = { 0: '待处理', 1: '打印中', 2: '待取件', 3: '已完成', 4: '已取消' }
  return map[status] || '未知'
}

const getStatusType = (status) => {
  const map = { 0: 'warning', 1: 'primary', 2: 'success', 3: 'info', 4: 'danger' }
  return map[status] || 'info'
}

const loadDashboardData = async () => {
  try {
    const orders = await orderApi.getAll()

    stats.value.totalOrders = orders.length
    stats.value.completedOrders = orders.filter(o => o.orderStatus === 3).length
    stats.value.pendingOrders = orders.filter(o => o.orderStatus === 0).length
    stats.value.totalIncome = orders.reduce((sum, o) => sum + (o.totalPrice || 0), 0).toFixed(2)

    recentOrders.value = orders.slice(0, 5)
  } catch (error) {
    console.error('加载数据失败', error)
  }
}

const goToOrders = () => {
  router.push('/orders')
}

const viewOrder = (id) => {
  router.push(`/orders/${id}`)
}

onMounted(() => {
  loadDashboardData()
})
</script>

<style scoped>
.dashboard {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --surface: #ffffff;
  --muted: #6b7280;
  --border: #e5e7eb;
  padding: 0;
  padding-bottom: 40px;
  background: radial-gradient(circle at 10% 0%, rgba(79, 70, 229, 0.08), transparent 28%),
    radial-gradient(circle at 90% 10%, rgba(124, 58, 237, 0.08), transparent 26%),
    linear-gradient(180deg, #f7f8fb 0%, #f3f4f6 100%);
  min-height: 100%;
}

.stats-row {
  margin-bottom: 24px;
}

/* 【动画部分】页面淡入 */
.fade-slide-in {
  animation: fadeIn 0.6s cubic-bezier(0.16, 1, 0.3, 1) forwards;
}

.slide-up-in {
  opacity: 0;
  animation: slideUp 0.6s cubic-bezier(0.16, 1, 0.3, 1) 0.25s forwards;
}

@keyframes fadeIn {
  from { opacity: 0; transform: translateY(12px); }
  to { opacity: 1; transform: translateY(0); }
}

@keyframes slideUp {
  from { opacity: 0; transform: translateY(18px); }
  to { opacity: 1; transform: translateY(0); }
}

/* 【UI美化部分】玻璃卡容器 */
.glass-panel {
  background: rgba(255, 255, 255, 0.92);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border: 1px solid rgba(255, 255, 255, 0.65);
  border-radius: 18px;
  box-shadow: 0 16px 48px rgba(15, 23, 42, 0.08), 0 2px 10px rgba(15, 23, 42, 0.04);
  overflow: hidden;
}

/* 【UI美化部分】统计卡样式 */
.modern-stat-card {
  position: relative;
  padding: 24px;
  cursor: pointer;
  transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
  display: flex;
  flex-direction: column;
  justify-content: center;
  opacity: 0;
  animation: fadeIn 0.65s cubic-bezier(0.16, 1, 0.3, 1) forwards;
  margin-bottom: 16px;
  border-radius: 16px;
}

.modern-stat-card:hover {
  transform: translateY(-4px) scale(1.01);
  box-shadow: 0 14px 28px rgba(15, 23, 42, 0.12);
}

.modern-stat-card:active {
  transform: translateY(-1px) scale(0.995);
}

/* 【UI美化部分】渐变配色 */
.modern-stat-card.purple {
  background: linear-gradient(135deg, #eef2ff 0%, #e0e7ff 100%);
  color: #4f46e5;
}
.modern-stat-card.green {
  background: linear-gradient(135deg, #ecfdf5 0%, #d1fae5 100%);
  color: #059669;
}
.modern-stat-card.yellow {
  background: linear-gradient(135deg, #fffbeb 0%, #fef3c7 100%);
  color: #d97706;
}
.modern-stat-card.pink {
  background: linear-gradient(135deg, #fdf2f8 0%, #fce7f3 100%);
  color: #db2777;
}

.stat-content {
  position: relative;
  z-index: 2;
}

.stat-number {
  font-size: 32px;
  font-weight: 800;
  margin-bottom: 8px;
  letter-spacing: -0.5px;
}

.stat-label {
  font-size: 13px;
  font-weight: 700;
  opacity: 0.85;
  text-transform: uppercase;
  letter-spacing: 0.55px;
}

/* 【UI美化部分】圆形柔光装饰 */
.stat-deco {
  position: absolute;
  right: -18px;
  bottom: -18px;
  width: 110px;
  height: 110px;
  border-radius: 50%;
  opacity: 0.12;
  background: currentColor;
  transform: scale(1);
  transition: all 0.4s ease;
}

.modern-stat-card:hover .stat-deco {
  transform: scale(1.2);
  opacity: 0.18;
}

/* 最近订单区域 */
.recent-section {
  padding: 24px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.04);
}

.section-header h3 {
  font-size: 18px;
  font-weight: 800;
  color: #0f172a;
  margin: 0;
}

.view-all-btn {
  background: linear-gradient(135deg, var(--primary) 0%, var(--primary-2) 100%);
  border: none;
  box-shadow: 0 6px 14px rgba(79, 70, 229, 0.25);
  transition: all 0.25s ease;
}

.view-all-btn:hover {
  transform: translateY(-1px);
  box-shadow: 0 10px 20px rgba(79, 70, 229, 0.32);
}

.price {
  color: #ef4444;
  font-weight: 700;
  font-size: 15px;
}

/* 【UI美化部分】表格去边框且留白 */
:deep(.modern-table) {
  --el-table-border-color: transparent;
  --el-table-header-bg-color: transparent;
  background-color: transparent;
}
:deep(.modern-table tr) {
  background-color: transparent;
}
:deep(.modern-table th.el-table__cell) {
  background-color: #f9fafb !important;
  border-bottom: none !important;
}
:deep(.modern-table td.el-table__cell) {
  border-bottom: 1px solid #f3f4f6;
  padding: 12px 0;
}

.modern-tag {
  font-weight: 700;
  border: none;
  padding: 0 12px;
}

/* 移动端列表 */
.mobile-recent-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-top: 16px;
}

/* 【动画部分】移动卡片上滑入场 + 点击缩放反馈 */
.modern-list-item {
  padding: 16px;
  background: #ffffff;
  border: 1px solid #f3f4f6;
  border-radius: 16px;
  box-shadow: 0 8px 24px rgba(15, 23, 42, 0.08);
  cursor: pointer;
  transition: transform 0.18s ease, box-shadow 0.18s ease;
  opacity: 0;
  animation: slideUp 0.5s forwards;
}

.modern-list-item:active {
  transform: scale(0.98);
  box-shadow: 0 4px 12px rgba(15, 23, 42, 0.12);
  background: #f9fafb;
}

.recent-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.recent-row:last-child {
  margin-bottom: 0;
}

.recent-num {
  font-weight: 800;
  color: #0f172a;
  font-size: 15px;
}

.recent-service {
  font-weight: 600;
  color: #6b7280;
  font-size: 14px;
}

.recent-price {
  font-weight: 800;
  color: #ef4444;
  font-size: 16px;
}
</style>
