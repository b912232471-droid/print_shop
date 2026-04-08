<template>
  <div class="order-list">
    <!-- 筛选提示 -->
    <el-alert
      v-if="filterInfo"
      :title="filterInfo"
      type="info"
      :closable="true"
      @close="clearFilter"
      class="alert-modern"
    >
      <template #default>
        <span>{{ filterInfo }}</span>
        <el-button type="text" size="small" @click="clearFilter" class="link-quiet">
          清除筛选
        </el-button>
      </template>
    </el-alert>

    <el-card shadow="never" :body-style="{ padding: isMobile ? '12px' : '20px' }" class="panel-card">
      <!-- 筛选区域 -->
      <div class="filter-bar" :class="{ 'mobile-filter': isMobile }">
        <div class="filter-left">
          <el-input
            v-model="searchKeyword"
            :placeholder="isMobile ? '搜索' : '搜索订单号 / 取货码 / 用户'"
            :style="{ width: isMobile ? '100%' : '300px' }"
            clearable
            class="input-elevated"
          >
            <template #prefix>
              <el-icon><Search /></el-icon>
            </template>
          </el-input>

          <el-select
            v-model="filterStatus"
            placeholder="状态"
            :style="{ width: isMobile ? '100%' : '150px' }"
            clearable
            class="select-elevated"
          >
            <el-option label="全部" :value="null" />
            <el-option label="待处理" :value="0" />
            <el-option label="打印中" :value="1" />
            <el-option label="待取件" :value="2" />
            <el-option label="已完成" :value="3" />
            <el-option label="已取消" :value="4" />
          </el-select>
        </div>

        <el-button
          type="primary"
          :icon="Refresh"
          @click="loadOrders"
          :loading="loading"
          class="btn-gradient"
        >
          {{ isMobile ? '' : '刷新' }}
        </el-button>
      </div>

      <!-- 桌面表格 -->
      <el-table
        v-if="!isMobile"
        :data="filteredOrders"
        v-loading="loading"
        style="width: 100%; margin-top: 20px"
        stripe
        class="modern-table"
      >
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="queueNumber" label="订单号" width="150" />
        <el-table-column prop="userName" label="用户" width="120">
          <template #default="{ row }">
            {{ row.userName || '未设置' }}
          </template>
        </el-table-column>
        <el-table-column prop="serviceName" label="服务" min-width="120" />
        <el-table-column prop="storeName" label="门店" min-width="120">
          <template #default="{ row }">
            {{ row.storeName || '未设置' }}
          </template>
        </el-table-column>
        <el-table-column prop="appointTime" label="预约时间" width="180" />
        <el-table-column prop="totalPrice" label="金额" width="100">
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
        <el-table-column prop="fetchCode" label="取件码" width="120" />
        <el-table-column label="操作" width="250" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" size="small" @click="viewDetail(row.id)" class="text-btn">
              详情
            </el-button>
            <el-button v-if="row.orderStatus < 3" type="success" size="small" @click="updateStatus(row)" class="text-btn">
              更新
            </el-button>
            <el-button v-if="row.orderStatus >= 3" type="danger" size="small" @click="deleteOrder(row)" class="text-btn">
              删除
            </el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 移动端卡片列表 -->
      <div v-if="isMobile" class="mobile-order-list">
        <div
          v-for="(order, idx) in filteredOrders"
          :key="order.id"
          class="order-mobile-card soft-card"
          @click="viewDetail(order.id)"
          :style="{ animationDelay: `${0.12 * idx}s` }"
        >
          <div class="order-card-header">
            <span class="order-num-mobile">{{ order.queueNumber }}</span>
            <el-tag :type="getStatusType(order.orderStatus)" size="small" class="modern-tag" effect="light" round>
              {{ getStatusText(order.orderStatus) }}
            </el-tag>
          </div>
          <div class="order-card-body">
            <div class="info-row-mobile">
              <span class="label-mobile">用户</span>
              <span class="value-mobile">{{ order.userName || '未设置' }}</span>
            </div>
            <div class="info-row-mobile">
              <span class="label-mobile">服务</span>
              <span class="value-mobile">{{ order.serviceName || '服务ID: ' + order.serviceId }}</span>
            </div>
            <div class="info-row-mobile">
              <span class="label-mobile">门店</span>
              <span class="value-mobile">{{ order.storeName || '未设置' }}</span>
            </div>
            <div class="info-row-mobile">
              <span class="label-mobile">时间</span>
              <span class="value-mobile">{{ order.appointTime }}</span>
            </div>
            <div class="info-row-mobile" v-if="order.fetchCode">
              <span class="label-mobile">取件码</span>
              <span class="value-mobile code-value">{{ order.fetchCode }}</span>
            </div>
          </div>
          <div class="order-card-footer">
            <span class="order-time-mobile">{{ order.createTime }}</span>
            <span class="order-price-mobile">￥{{ order.totalPrice }}</span>
          </div>
        </div>
      </div>
    </el-card>

    <!-- 更新状态对话框 -->
    <el-dialog
      v-model="statusDialogVisible"
      :title="isMobile ? '更新状态' : '更新订单状态'"
      :width="isMobile ? '90%' : '400px'"
      class="dialog-modern"
    >
      <el-form>
        <el-form-item label="当前状态">
          <el-tag>{{ getStatusText(currentOrder.orderStatus) }}</el-tag>
        </el-form-item>
        <el-form-item label="新状态">
          <el-select v-model="newStatus" placeholder="选择状态" style="width: 100%">
            <el-option label="待处理" :value="0" />
            <el-option label="打印中" :value="1" />
            <el-option label="待取件" :value="2" />
            <el-option label="已完成" :value="3" />
            <el-option label="已取消" :value="4" />
          </el-select>
        </el-form-item>
        <el-form-item label="取件码" v-if="newStatus >= 2">
          <el-input v-model="fetchCode" placeholder="输入取件码" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="statusDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="confirmUpdateStatus">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Refresh } from '@element-plus/icons-vue'
import { orderApi } from '@/api'

const props = defineProps({
  isMobile: {
    type: Boolean,
    default: false
  }
})

const router = useRouter()

const loading = ref(false)
const orders = ref([])
const searchKeyword = ref('')
const filterStatus = ref(null)
const filterInfo = ref('')

const statusDialogVisible = ref(false)
const currentOrder = ref({})
const newStatus = ref(0)
const fetchCode = ref('')

const filteredOrders = computed(() => {
  let result = orders.value

  // URL 携带的筛选
  const urlParams = new URLSearchParams(window.location.search)
  const userIdFilter = urlParams.get('userId')
  const statusFilter = urlParams.get('status')

  if (userIdFilter) {
    result = result.filter(order => order.userId == userIdFilter)
  }

  if (statusFilter !== null && statusFilter !== undefined) {
    result = result.filter(order => order.orderStatus == parseInt(statusFilter))
    if (filterStatus.value === null) {
      filterStatus.value = parseInt(statusFilter)
    }
  }

  if (searchKeyword.value) {
    const keyword = searchKeyword.value.toLowerCase()
    result = result.filter(order =>
      order.queueNumber?.toLowerCase().includes(keyword) ||
      order.fetchCode?.toLowerCase().includes(keyword) ||
      order.userName?.toLowerCase().includes(keyword)
    )
  }

  if (filterStatus.value !== null) {
    result = result.filter(order => order.orderStatus === filterStatus.value)
  }

  return result
})

const getStatusText = (status) => {
  const map = { 0: '待处理', 1: '打印中', 2: '待取件', 3: '已完成', 4: '已取消' }
  return map[status] || '未知'
}

const getStatusType = (status) => {
  const map = { 0: 'warning', 1: 'primary', 2: 'success', 3: 'info', 4: 'danger' }
  return map[status] || 'info'
}

const loadOrders = async () => {
  loading.value = true
  try {
    const data = await orderApi.getAll()
    orders.value = data || []

    const urlParams = new URLSearchParams(window.location.search)
    const userIdFilter = urlParams.get('userId')
    const statusFilter = urlParams.get('status')

    if (userIdFilter) {
      const user = data.find(o => o.userId == userIdFilter)
      if (user && user.userName) {
        filterInfo.value = `正在查看用户 “${user.userName}” 的订单`
      } else {
        filterInfo.value = `正在查看用户 ID ${userIdFilter} 的订单`
      }
    } else if (statusFilter !== null && statusFilter !== undefined) {
      const statusText = getStatusText(parseInt(statusFilter))
      filterInfo.value = `正在查看 ${statusText} 订单`
    } else {
      filterInfo.value = ''
    }
  } catch (error) {
    console.error('加载订单失败', error)
    ElMessage.error('加载订单失败')
  } finally {
    loading.value = false
  }
}

const clearFilter = () => {
  filterInfo.value = ''
  filterStatus.value = null
  searchKeyword.value = ''
  router.replace('/orders').then(() => {
    loadOrders()
  })
}

const viewDetail = (id) => {
  router.push(`/orders/${id}`)
}

const updateStatus = (order) => {
  currentOrder.value = order
  newStatus.value = order.orderStatus
  fetchCode.value = order.fetchCode || ''
  statusDialogVisible.value = true
}

const confirmUpdateStatus = async () => {
  try {
    await orderApi.updateStatus(currentOrder.value.id, newStatus.value, fetchCode.value)
    ElMessage.success('状态更新成功')
    statusDialogVisible.value = false
    loadOrders()
  } catch (error) {
    console.error('更新状态失败', error)
    ElMessage.error('更新状态失败')
  }
}

const deleteOrder = async (order) => {
  ElMessageBox.confirm(
    `确定删除订单 ${order.queueNumber} 吗？删除后无法恢复！`,
    '删除确认',
    {
      confirmButtonText: '确定删除',
      cancelButtonText: '取消',
      type: 'warning'
    }
  ).then(async () => {
    try {
      await orderApi.deleteOrder(order.id)
      ElMessage.success('订单删除成功')
      loadOrders()
    } catch (error) {
      console.error('删除订单失败', error)
      ElMessage.error('删除失败')
    }
  }).catch(() => {
    // 用户取消
  })
}

onMounted(() => {
  loadOrders()
})
</script>

<style scoped>
/* 【UI美化部分】基础布局与色彩 */
.order-list {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --surface: #ffffff;
  --muted: #6b7280;
  --border: #e5e7eb;
  --shadow: 0 14px 38px rgba(15, 23, 42, 0.08);
}

.panel-card {
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.6);
  box-shadow: var(--shadow);
  background: linear-gradient(145deg, #ffffff 0%, #f8fafc 100%);
}

.alert-modern {
  border-radius: 12px;
  border: 1px solid #e5e7eb;
  box-shadow: 0 6px 20px rgba(15, 23, 42, 0.06);
  background: #f8fafc;
}

.link-quiet {
  color: var(--primary);
  font-weight: 600;
}

.filter-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}

.filter-left {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
  flex: 1;
}

.mobile-filter {
  flex-direction: column;
  align-items: stretch;
}

.mobile-filter .filter-left {
  width: 100%;
}

.mobile-filter .el-button {
  width: 100%;
}

.input-elevated :deep(.el-input__wrapper),
.select-elevated :deep(.el-input__wrapper) {
  border-radius: 12px;
  box-shadow: inset 0 0 0 1px var(--border);
  background: #f9fafb;
  transition: all 0.25s ease;
}

.input-elevated :deep(.el-input__wrapper:hover),
.select-elevated :deep(.el-input__wrapper:hover) {
  box-shadow: inset 0 0 0 1px #d1d5db;
  background: #ffffff;
}

.input-elevated :deep(.el-input__wrapper.is-focus),
.select-elevated :deep(.el-input__wrapper.is-focus) {
  box-shadow: inset 0 0 0 2px rgba(79, 70, 229, 0.35), 0 10px 25px rgba(79, 70, 229, 0.15);
  background: #ffffff;
}

.btn-gradient {
  height: 40px;
  padding: 0 16px;
  border: none;
  border-radius: 12px;
  background: linear-gradient(120deg, var(--primary) 0%, var(--primary-2) 100%);
  box-shadow: 0 10px 24px rgba(79, 70, 229, 0.32);
  transition: transform 0.18s ease, box-shadow 0.18s ease, filter 0.2s ease;
}

.btn-gradient:hover {
  transform: translateY(-1px);
  box-shadow: 0 14px 28px rgba(79, 70, 229, 0.35);
}

.btn-gradient:active {
  transform: translateY(0);
  box-shadow: 0 8px 18px rgba(79, 70, 229, 0.28);
}

.text-btn {
  font-weight: 700;
}

.price {
  color: #ef4444;
  font-weight: 700;
}

/* 【UI美化部分】表格软边卡片 */
:deep(.modern-table) {
  --el-table-border-color: transparent;
  --el-table-header-bg-color: transparent;
  background: transparent;
  border-radius: 16px;
  overflow: hidden;
  box-shadow: inset 0 0 0 1px #eef2f7;
}
:deep(.modern-table th.el-table__cell) {
  background: #f8fafc !important;
  border-bottom: none !important;
  color: #475569;
  font-weight: 700;
}
:deep(.modern-table td.el-table__cell) {
  border-bottom: 1px solid #f1f5f9;
  padding: 12px 0;
}

.modern-tag {
  font-weight: 700;
  border: none;
  padding: 0 12px;
}

/* 【UI美化部分 + 动画部分】移动卡片 */
.mobile-order-list {
  margin-top: 16px;
  padding-bottom: 40px;
  display: grid;
  gap: 14px;
}

.soft-card {
  padding: 0;
  border-radius: 16px;
  background: #ffffff;
  border: 1px solid #e5e7eb;
  box-shadow: 0 12px 26px rgba(15, 23, 42, 0.1);
  overflow: hidden;
  cursor: pointer;
  animation: slideUp 0.45s cubic-bezier(0.16, 1, 0.3, 1) forwards;
  opacity: 0;
  transition: transform 0.16s ease, box-shadow 0.16s ease;
}

.soft-card:active {
  transform: scale(0.985);
  box-shadow: 0 8px 18px rgba(15, 23, 42, 0.12);
}

.order-card-header {
  padding: 14px 16px;
  background: linear-gradient(135deg, rgba(79, 70, 229, 0.12), rgba(124, 58, 237, 0.12));
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.order-num-mobile {
  font-size: 18px;
  font-weight: 800;
  color: #111827;
}

.order-card-body {
  padding: 14px 16px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.info-row-mobile {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.label-mobile {
  font-size: 13px;
  font-weight: 700;
  color: #6b7280;
}

.value-mobile {
  font-size: 14px;
  font-weight: 700;
  color: #111827;
  text-align: right;
}

.code-value {
  color: #4f46e5;
  font-family: 'Courier New', monospace;
}

.order-card-footer {
  padding: 12px 16px;
  background: #f8fafc;
  display: flex;
  justify-content: space-between;
  align-items: center;
  border-top: 1px solid #eef2f7;
}

.order-time-mobile {
  font-size: 12px;
  color: #94a3b8;
  font-weight: 600;
}

.order-price-mobile {
  font-size: 18px;
  font-weight: 800;
  color: #ef4444;
}

@keyframes slideUp {
  from { opacity: 0; transform: translateY(14px); }
  to { opacity: 1; transform: translateY(0); }
}

/* 【动画部分】对话框细节 */
:deep(.el-dialog.dialog-modern) {
  border-radius: 14px;
  box-shadow: 0 20px 60px rgba(15, 23, 42, 0.18);
}
:deep(.el-dialog__header) {
  padding-bottom: 8px;
}
:deep(.el-dialog__body) {
  padding-top: 4px;
}
</style>
