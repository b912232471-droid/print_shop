<template>
  <div class="order-detail">
    <div class="detail-header">
      <el-button @click="goBack" :icon="ArrowLeft" class="btn-ghost">返回</el-button>
      <h2>订单详情</h2>
    </div>

    <div v-loading="loading" class="detail-content fade-in">
      <!-- 订单信息卡片 -->
      <div class="detail-card glass-panel">
        <div class="card-header">
          <h3>订单信息</h3>
          <el-tag :type="getStatusType(order.orderStatus)" class="status-pill" effect="light" round>
            {{ getStatusText(order.orderStatus) }}
          </el-tag>
        </div>

        <div class="info-grid">
          <div class="info-item">
            <span class="info-label">订单号</span>
            <span class="info-value">{{ order.queueNumber }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">下单用户</span>
            <span class="info-value">{{ order.userName || '未设置' }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">用户手机</span>
            <span class="info-value">{{ order.userPhone || '未绑定' }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">服务项目</span>
            <span class="info-value">{{ order.serviceName || '服务ID: ' + order.serviceId }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">预约时间</span>
            <span class="info-value">{{ order.appointTime }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">打印门店</span>
            <span class="info-value">{{ order.storeName || '未设置' }}</span>
          </div>
          <div class="info-item" v-if="order.storeAddress">
            <span class="info-label">门店地址</span>
            <span class="info-value">{{ order.storeAddress }}</span>
          </div>
          <div class="info-item" v-if="order.fetchCode">
            <span class="info-label">取件码</span>
            <span class="info-value code-highlight">{{ order.fetchCode }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">订单金额</span>
            <span class="info-value price-highlight">￥{{ order.totalPrice }}</span>
          </div>
        </div>
      </div>

      <!-- 文件信息卡片 -->
      <div class="detail-card glass-panel" v-if="files.length > 0">
        <div class="card-header">
          <h3>打印文件 ({{ files.length }})</h3>
        </div>
        <div class="files-list">
          <div v-for="(file, index) in files" :key="file.id" class="file-item" :style="{ animationDelay: `${0.08 * index}s` }">
            <div class="file-icon">📄</div>
            <div class="file-info">
              <div class="file-name">{{ file.fileName }}</div>
              <div class="file-time">{{ file.uploadTime }}</div>
            </div>
            <div class="file-actions">
              <el-button type="success" size="small" @click="previewFile(file)" class="ghost-btn">
                预览
              </el-button>
              <el-button type="primary" size="small" @click="downloadFile(file)" class="ghost-btn">
                下载
              </el-button>
            </div>
          </div>
        </div>
      </div>
      <div class="detail-card glass-panel empty-card" v-else>
        <h3>打印文件</h3>
        <el-empty description="该订单暂无上传文件" :image-size="100" />
      </div>

      <!-- 操作区域 -->
      <div class="action-area" v-if="order.orderStatus < 3">
        <el-button type="primary" size="large" class="btn-gradient" @click="showUpdateDialog">
          更新订单状态
        </el-button>
      </div>
    </div>

    <!-- 更新状态对话框 -->
    <el-dialog
      v-model="dialogVisible"
      title="更新订单状态"
      :width="isMobile ? '90%' : '420px'"
      class="dialog-modern"
    >
      <el-form>
        <el-form-item label="当前状态">
          <el-tag>{{ getStatusText(order.orderStatus) }}</el-tag>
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
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="confirmUpdate">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { ArrowLeft } from '@element-plus/icons-vue'
import { orderApi, fileApi } from '@/api'

const props = defineProps({
  isMobile: {
    type: Boolean,
    default: false
  }
})

const route = useRoute()
const router = useRouter()

const loading = ref(false)
const order = ref({})
const files = ref([])
const dialogVisible = ref(false)
const newStatus = ref(0)
const fetchCode = ref('')

const getStatusText = (status) => {
  const map = { 0: '待处理', 1: '打印中', 2: '待取件', 3: '已完成', 4: '已取消' }
  return map[status] || '未知'
}

const getStatusType = (status) => {
  const map = { 0: 'warning', 1: 'primary', 2: 'success', 3: 'info', 4: 'danger' }
  return map[status] || 'info'
}

const loadOrderDetail = async () => {
  loading.value = true
  try {
    const orderId = route.params.id
    const [orderData, fileData] = await Promise.all([
      orderApi.getById(orderId),
      fileApi.getByOrderId(orderId)
    ])
    order.value = orderData
    files.value = fileData || []
  } catch (error) {
    console.error('加载订单详情失败', error)
    ElMessage.error('加载订单详情失败')
  } finally {
    loading.value = false
  }
}

const previewFile = (file) => {
  const url = fileApi.getDownloadUrl(file.fileUrl, file.id)
  const ext = file.fileName.substring(file.fileName.lastIndexOf('.')).toLowerCase()

  if (['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'].includes(ext)) {
    window.open(url, '_blank')
    return
  }
  if (ext === '.pdf') {
    window.open(url, '_blank')
    return
  }
  if (['.doc', '.docx', '.xls', '.xlsx', '.ppt', '.pptx'].includes(ext)) {
    ElMessage.warning('该类型不支持在线预览，请下载后查看')
    return
  }
  window.open(url, '_blank')
}

const downloadFile = (file) => {
  const url = fileApi.getDownloadUrl(file.fileUrl, file.id)
  const link = document.createElement('a')
  link.href = url
  link.download = file.fileName
  link.style.display = 'none'
  document.body.appendChild(link)
  link.click()
  document.body.removeChild(link)
  ElMessage.success('已开始下载 ' + file.fileName)
}

const showUpdateDialog = () => {
  newStatus.value = order.value.orderStatus
  fetchCode.value = order.value.fetchCode || ''
  dialogVisible.value = true
}

const confirmUpdate = async () => {
  try {
    await orderApi.updateStatus(order.value.id, newStatus.value, fetchCode.value)
    ElMessage.success('状态更新成功')
    dialogVisible.value = false
    loadOrderDetail()
  } catch (error) {
    ElMessage.error('更新失败')
  }
}

const goBack = () => {
  router.back()
}

onMounted(() => {
  loadOrderDetail()
})
</script>

<style scoped>
.order-detail {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --muted: #6b7280;
  --border: #e5e7eb;
  --shadow: 0 18px 48px rgba(15, 23, 42, 0.12);
  padding-bottom: 60px;
}

.detail-header {
  display: flex;
  align-items: center;
  gap: 16px;
  margin-bottom: 24px;
}

.detail-header h2 {
  font-size: 24px;
  font-weight: 900;
  color: #0f172a;
  margin: 0;
}

.btn-ghost {
  border: 1px solid var(--border);
  background: #fff;
  border-radius: 12px;
  transition: all 0.2s ease;
}

.btn-ghost:hover {
  box-shadow: 0 10px 22px rgba(15, 23, 42, 0.12);
}

.detail-content {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

/* 【UI美化部分】玻璃卡 */
.detail-card {
  background: rgba(255, 255, 255, 0.96);
  border: 1px solid rgba(255, 255, 255, 0.7);
  border-radius: 18px;
  box-shadow: var(--shadow);
  padding: 22px 22px 24px;
  position: relative;
  overflow: hidden;
}

.detail-card::after {
  content: '';
  position: absolute;
  inset: 1px;
  border-radius: 16px;
  padding: 1px;
  background: linear-gradient(135deg, rgba(79, 70, 229, 0.14), rgba(124, 58, 237, 0.12));
  -webkit-mask: linear-gradient(#000, #000) content-box, linear-gradient(#000, #000);
  -webkit-mask-composite: xor;
  mask-composite: exclude;
  pointer-events: none;
}

.glass-panel {
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.card-header h3 {
  margin: 0;
  font-size: 18px;
  font-weight: 800;
  color: #0f172a;
}

.status-pill {
  font-weight: 700;
  padding: 0 12px;
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
  gap: 16px;
}

.info-item {
  display: flex;
  flex-direction: column;
  gap: 6px;
  padding: 12px 14px;
  border-radius: 12px;
  background: #f9fafb;
  box-shadow: inset 0 0 0 1px #eef2f7;
}

.info-label {
  font-size: 13px;
  font-weight: 700;
  color: var(--muted);
}

.info-value {
  font-size: 15px;
  font-weight: 800;
  color: #0f172a;
  word-break: break-word;
}

.code-highlight {
  color: #4f46e5;
  font-family: 'Courier New', monospace;
  letter-spacing: 0.6px;
}

.price-highlight {
  color: #ef4444;
  font-size: 18px;
}

.files-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

/* 【动画部分】文件项滑入 */
.file-item {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 14px 16px;
  border-radius: 14px;
  background: #f8fafc;
  box-shadow: inset 0 0 0 1px #eef2f7;
  animation: slideUp 0.45s cubic-bezier(0.16, 1, 0.3, 1) forwards;
  opacity: 0;
}

.file-icon {
  font-size: 26px;
}

.file-info {
  flex: 1;
}

.file-name {
  font-weight: 800;
  color: #0f172a;
  margin-bottom: 4px;
}

.file-time {
  font-size: 12px;
  color: #94a3b8;
  font-weight: 600;
}

.file-actions {
  display: flex;
  gap: 8px;
  flex-shrink: 0;
}

.ghost-btn {
  border-radius: 10px;
  border: 1px solid #e5e7eb;
  background: #fff;
  box-shadow: 0 8px 18px rgba(15, 23, 42, 0.08);
}

.empty-card {
  text-align: center;
}

.action-area {
  text-align: center;
  margin-top: 8px;
}

/* 【动画部分】渐变浮动按钮 */
.btn-gradient {
  min-width: 200px;
  height: 46px;
  border-radius: 14px;
  border: none;
  background: linear-gradient(120deg, var(--primary) 0%, var(--primary-2) 100%);
  box-shadow: 0 14px 30px rgba(79, 70, 229, 0.32);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.btn-gradient:hover {
  transform: translateY(-1px);
  box-shadow: 0 18px 38px rgba(79, 70, 229, 0.36);
}

.btn-gradient:active {
  transform: translateY(0);
  box-shadow: 0 12px 22px rgba(79, 70, 229, 0.28);
}

/* 对话框样式 */
:deep(.el-dialog.dialog-modern) {
  border-radius: 16px;
  box-shadow: 0 24px 70px rgba(15, 23, 42, 0.2);
}

:deep(.el-dialog__header) {
  padding-bottom: 8px;
}

:deep(.el-dialog__body) {
  padding-top: 6px;
}

/* 动画 */
@keyframes slideUp {
  from { opacity: 0; transform: translateY(14px); }
  to { opacity: 1; transform: translateY(0); }
}

@keyframes fadeInSoft {
  from { opacity: 0; transform: translateY(10px); }
  to { opacity: 1; transform: translateY(0); }
}

.fade-in {
  animation: fadeInSoft 0.55s cubic-bezier(0.16, 1, 0.3, 1);
}

@media (max-width: 768px) {
  .info-grid {
    grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
  }
  .detail-card {
    padding: 18px 16px 20px;
  }
}
</style>
