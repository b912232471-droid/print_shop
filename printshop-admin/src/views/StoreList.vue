<template>
  <div class="store-list">
    <div class="page-header">
      <h2>门店管理</h2>
      <div class="header-actions">
        <el-button :icon="Refresh" @click="loadStores" :loading="loading" class="btn-ghost">
          {{ isMobile ? '' : '刷新' }}
        </el-button>
        <el-button type="primary" @click="showAddDialog" class="btn-gradient">
          <el-icon><Plus /></el-icon>
          {{ isMobile ? '新增' : '新增门店' }}
        </el-button>
      </div>
    </div>

    <!-- 桌面表格 -->
    <el-table
      v-if="!isMobile"
      :data="stores"
      stripe
      v-loading="loading"
      class="modern-table"
    >
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="deviceCode" label="设备号" width="100" />
      <el-table-column prop="shortName" label="门店名称" min-width="120" />
      <el-table-column prop="address" label="地址" min-width="200" show-overflow-tooltip />
      <el-table-column prop="phone" label="电话" width="120" />
      <el-table-column prop="hours" label="营业时间" width="120" />
      <el-table-column label="提供服务" min-width="150">
        <template #default="{ row }">
          <div class="service-tags">
            <el-tag
              v-for="service in (row.services || '').split(',')"
              :key="service"
              size="small"
              class="modern-tag"
              effect="light"
              round
            >
              {{ service }}
            </el-tag>
          </div>
        </template>
      </el-table-column>
      <el-table-column label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'danger'" class="modern-tag" effect="light" round>
            {{ row.status === 1 ? '营业中' : '已停业' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="180" fixed="right">
        <template #default="{ row }">
          <el-button size="small" @click="editStore(row)" class="text-btn">编辑</el-button>
          <el-button size="small" type="danger" @click="deleteStore(row)" class="text-btn">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 移动端卡片列表 -->
    <div v-else class="mobile-store-list">
      <div v-for="(store, idx) in stores" :key="store.id" class="mobile-store-card soft-card" :style="{ animationDelay: `${0.08 * idx}s` }">
        <div class="store-card-header">
          <h3>[{{ store.deviceCode }}] {{ store.shortName }}</h3>
          <el-tag :type="store.status === 1 ? 'success' : 'danger'" size="small" class="modern-tag" effect="light" round>
            {{ store.status === 1 ? '营业中' : '已停业' }}
          </el-tag>
        </div>
        <div class="store-card-body">
          <div class="info-row">
            <span class="label">地址</span>
            <span class="value">{{ store.address }}</span>
          </div>
          <div class="info-row">
            <span class="label">电话</span>
            <span class="value">{{ store.phone }}</span>
          </div>
          <div class="info-row">
            <span class="label">时间</span>
            <span class="value">{{ store.hours }}</span>
          </div>
          <div class="info-row">
            <span class="label">服务</span>
            <div class="service-tags">
              <el-tag
                v-for="service in (store.services || '').split(',')"
                :key="service"
                size="small"
                class="modern-tag"
                effect="light"
                round
              >
                {{ service }}
              </el-tag>
            </div>
          </div>
        </div>
        <div class="store-card-footer">
          <el-button size="small" @click="editStore(store)" class="text-btn">编辑</el-button>
          <el-button size="small" type="danger" @click="deleteStore(store)" class="text-btn">删除</el-button>
        </div>
      </div>
    </div>

    <!-- 新增/编辑对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑门店' : '新增门店'"
      width="800px"
      class="dialog-modern"
      @close="resetForm"
    >
      <el-form :model="form" label-width="100px" ref="formRef">
        <el-form-item label="门店名称" required>
          <el-input v-model="form.name" placeholder="完整门店名称" />
        </el-form-item>

        <el-form-item label="门店简称" required>
          <el-input v-model="form.shortName" placeholder="用于地图标注" maxlength="10" show-word-limit />
        </el-form-item>

        <el-form-item label="设备号">
          <el-input v-model="form.deviceCode" placeholder="如 513241" />
        </el-form-item>

        <el-form-item label="门店图片">
          <div class="image-upload-section">
            <el-upload
              class="store-image-uploader"
              :action="uploadUrl"
              :show-file-list="false"
              :on-success="handleUploadSuccess"
              :on-error="handleUploadError"
              :before-upload="beforeUpload"
              accept="image/*"
            >
              <div class="upload-area">
                <img v-if="form.imageUrl && form.imageUrl !== '/images/store-default.jpg'" :src="getImageUrl(form.imageUrl)" class="store-image-preview" />
                <div v-else class="upload-placeholder">
                  <el-icon :size="50"><Plus /></el-icon>
                  <div class="upload-text">点击上传门店图片</div>
                  <div class="upload-hint">建议 160x160px，≤2MB</div>
                </div>
              </div>
            </el-upload>
            <div class="image-tips">
              <el-button size="small" @click="form.imageUrl = '/images/store-default.jpg'">使用默认图片</el-button>
            </div>
          </div>
        </el-form-item>

        <el-form-item label="详细地址" required>
          <el-input v-model="form.address" type="textarea" :rows="2" placeholder="详细地址" />
        </el-form-item>

        <el-form-item label="地图选点" required>
          <div class="map-selector">
            <div class="map-tips">
              <el-alert type="info" :closable="false">
                <template #default>在地图上点击选择门店位置，或手动输入经纬度</template>
              </el-alert>
            </div>
            <div id="map-container" class="map-container"></div>
            <div class="location-info">
              <div class="coord-row">
                <el-input v-model="form.latitude" placeholder="纬度" @change="updateMapCenter" />
                <el-input v-model="form.longitude" placeholder="经度" @change="updateMapCenter" />
              </div>
              <div class="coord-hint">提示：点击地图或直接输入经纬度</div>
            </div>
          </div>
        </el-form-item>

        <el-form-item label="联系电话">
          <el-input v-model="form.phone" placeholder="400-778-1811" />
        </el-form-item>

        <el-form-item label="营业时间">
          <el-input v-model="form.hours" placeholder="08:00-20:00" />
        </el-form-item>

        <el-form-item label="提供服务">
          <el-checkbox-group v-model="selectedServices">
            <el-checkbox label="文件">文件打印</el-checkbox>
            <el-checkbox label="照片">照片冲印</el-checkbox>
            <el-checkbox label="证件照">证件照</el-checkbox>
            <el-checkbox label="复印">复印扫描</el-checkbox>
            <el-checkbox label="24小时自助">24小时自助</el-checkbox>
          </el-checkbox-group>
          <div class="selected-text">已选：{{ selectedServices.join(', ') || '无' }}</div>
        </el-form-item>

        <el-form-item label="门店状态">
          <el-radio-group v-model="form.status">
            <el-radio :value="1">营业中</el-radio>
            <el-radio :value="0">已停业</el-radio>
          </el-radio-group>
        </el-form-item>

        <el-form-item label="排序权重">
          <el-input-number v-model="form.sortOrder" :min="0" :max="999" />
          <span class="input-hint">数字越大越靠前</span>
        </el-form-item>
      </el-form>

      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, nextTick } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Refresh } from '@element-plus/icons-vue'
import { storeApi } from '@/api'

const props = defineProps({
  isMobile: {
    type: Boolean,
    default: false
  }
})

const loading = ref(false)
const stores = ref([])
const dialogVisible = ref(false)
const isEdit = ref(false)
const formRef = ref(null)
const isMobile = ref(props.isMobile || window.innerWidth <= 768)
const selectedServices = ref(['文件', '照片', '证件照', '复印'])
const uploadUrl = ref('/api/file/store-image')

let map = null
let marker = null

const form = ref({
  id: null,
  name: '',
  shortName: '',
  deviceCode: '',
  address: '',
  imageUrl: '/images/store-default.jpg',
  latitude: 22.8240,
  longitude: 108.3662,
  phone: '',
  hours: '09:00-21:00',
  services: '文件,照片,证件照,复印',
  status: 1,
  sortOrder: 0
})

const loadStores = async () => {
  loading.value = true
  try {
    stores.value = await storeApi.getAll()
  } catch (error) {
    console.error('加载门店失败', error)
    ElMessage.error('加载门店失败')
  } finally {
    loading.value = false
  }
}

const initMap = () => {
  if (typeof TMap === 'undefined') {
    ElMessage.error('地图API未加载，请检查密钥配置')
    return
  }
  const center = new TMap.LatLng(form.value.latitude, form.value.longitude)
  map = new TMap.Map('map-container', {
    center,
    zoom: 15,
    draggable: true
  })
  marker = new TMap.MultiMarker({
    map,
    styles: {
      marker: new TMap.MarkerStyle({ width: 25, height: 35, anchor: { x: 12.5, y: 35 } })
    },
    geometries: [{ id: 'marker1', position: center }]
  })
  map.on('click', (evt) => {
    const lat = evt.latLng.getLat()
    const lng = evt.latLng.getLng()
    form.value.latitude = lat.toFixed(7)
    form.value.longitude = lng.toFixed(7)
    marker.updateGeometries([{ id: 'marker1', position: new TMap.LatLng(lat, lng) }])
    ElMessage.success('位置已选择')
  })
}

const updateMapCenter = () => {
  if (!map) return
  const lat = parseFloat(form.value.latitude)
  const lng = parseFloat(form.value.longitude)
  if (isNaN(lat) || isNaN(lng)) return
  if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
    ElMessage.warning('经纬度范围不正确')
    return
  }
  const center = new TMap.LatLng(lat, lng)
  map.setCenter(center)
  if (marker) marker.updateGeometries([{ id: 'marker1', position: center }])
  ElMessage.success('地图位置已更新')
}

const showAddDialog = () => {
  isEdit.value = false
  dialogVisible.value = true
  nextTick(initMap)
}

const editStore = (row) => {
  isEdit.value = true
  form.value = { ...row }
  selectedServices.value = row.services ? row.services.split(',').map(s => s.trim()) : []
  dialogVisible.value = true
  nextTick(() => {
    initMap()
    const center = new TMap.LatLng(row.latitude, row.longitude)
    map.setCenter(center)
    marker.updateGeometries([{ id: 'marker1', position: center }])
  })
}

const deleteStore = (row) => {
  ElMessageBox.confirm(`确定删除门店 "${row.shortName}" 吗？`, '删除确认', { type: 'warning' })
    .then(async () => {
      try {
        await storeApi.delete(row.id)
        ElMessage.success('删除成功')
        loadStores()
      } catch (error) {
        ElMessage.error('删除失败')
      }
    })
    .catch(() => {})
}

const submitForm = async () => {
  if (!form.value.name || !form.value.shortName || !form.value.address) {
    ElMessage.warning('请填写必填项')
    return
  }
  if (!form.value.latitude || !form.value.longitude) {
    ElMessage.warning('请在地图上选择位置')
    return
  }
  form.value.services = selectedServices.value.join(',')
  try {
    if (isEdit.value) {
      await storeApi.update(form.value)
      ElMessage.success('更新成功')
    } else {
      await storeApi.create(form.value)
      ElMessage.success('新增成功')
    }
    dialogVisible.value = false
    loadStores()
  } catch (error) {
    ElMessage.error(isEdit.value ? '更新失败' : '新增失败')
  }
}

const resetForm = () => {
  form.value = {
    id: null,
    name: '',
    shortName: '',
    deviceCode: '',
    address: '',
    imageUrl: '/images/store-default.jpg',
    latitude: 22.8240,
    longitude: 108.3662,
    phone: '',
    hours: '09:00-21:00',
    services: '文件,照片,证件照,复印',
    status: 1,
    sortOrder: 0
  }
  selectedServices.value = ['文件', '照片', '证件照', '复印']
  if (map) {
    map.destroy()
    map = null
    marker = null
  }
}

const getImageUrl = (imageUrl) => {
  if (!imageUrl || imageUrl === '/images/store-default.jpg') return '/images/store-default.jpg'
  if (imageUrl.startsWith('http')) return imageUrl
  if (imageUrl.startsWith('/api/')) return imageUrl
  return `/api${imageUrl}`
}

const beforeUpload = (file) => {
  const isImage = file.type.startsWith('image/')
  const isLt2M = file.size / 1024 / 1024 < 2
  if (!isImage) {
    ElMessage.error('只能上传图片文件')
    return false
  }
  if (!isLt2M) {
    ElMessage.error('图片大小不能超过 2MB')
    return false
  }
  return true
}

const handleUploadSuccess = (response) => {
  if (response.code === 200) {
    form.value.imageUrl = response.imageUrl
    ElMessage.success('图片上传成功')
  } else {
    ElMessage.error('上传失败: ' + response.message)
  }
}

const handleUploadError = (error) => {
  console.error('上传失败', error)
  ElMessage.error('图片上传失败')
}

onMounted(loadStores)
</script>

<style scoped>
.store-list {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --border: #e5e7eb;
  --muted: #6b7280;
  padding: 20px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  gap: 12px;
}

.page-header h2 {
  font-size: 24px;
  font-weight: 900;
  color: #0f172a;
  margin: 0;
  flex: 1;
}

.header-actions {
  display: flex;
  gap: 12px;
  flex-shrink: 0;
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

.btn-gradient {
  border: none;
  border-radius: 12px;
  background: linear-gradient(120deg, var(--primary) 0%, var(--primary-2) 100%);
  box-shadow: 0 10px 24px rgba(79, 70, 229, 0.32);
  transition: transform 0.18s ease, box-shadow 0.18s ease;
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

.service-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}

/* 表格柔化 */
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

/* 移动端卡片 */
.mobile-store-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}
.soft-card {
  background: #fff;
  border: 1px solid #e5e7eb;
  border-radius: 16px;
  box-shadow: 0 12px 26px rgba(15, 23, 42, 0.1);
  padding: 16px;
  animation: slideUp 0.45s cubic-bezier(0.16, 1, 0.3, 1) forwards;
  opacity: 0;
  transition: transform 0.16s ease, box-shadow 0.16s ease;
}
.soft-card:active {
  transform: scale(0.985);
  box-shadow: 0 8px 18px rgba(15, 23, 42, 0.12);
}

.store-card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
  padding-bottom: 10px;
  border-bottom: 1px solid #eef2f7;
}
.store-card-header h3 {
  font-size: 16px;
  font-weight: 800;
  color: #0f172a;
  margin: 0;
}
.store-card-body {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin-bottom: 12px;
}
.info-row {
  display: flex;
  gap: 10px;
  font-size: 14px;
}
.info-row .label {
  font-weight: 700;
  color: #6b7280;
  width: 48px;
  flex-shrink: 0;
}
.info-row .value {
  color: #0f172a;
  font-weight: 700;
  flex: 1;
}
.store-card-footer {
  display: flex;
  gap: 12px;
  justify-content: flex-end;
}

@keyframes slideUp {
  from { opacity: 0; transform: translateY(12px); }
  to { opacity: 1; transform: translateY(0); }
}

/* 地图与上传 */
.map-selector { width: 100%; }
.map-tips { margin-bottom: 10px; }
.map-container {
  width: 100%;
  height: 400px;
  border-radius: 14px;
  border: 1px solid #e5e7eb;
  box-shadow: inset 0 0 0 1px #eef2f7;
  overflow: hidden;
}
.location-info { margin-top: 10px; }
.coord-row { display: flex; gap: 10px; }
.coord-hint { margin-top: 6px; font-size: 12px; color: #94a3b8; }

.image-upload-section { width: 100%; }
.upload-area {
  width: 160px;
  height: 160px;
  border: 2px dashed #cbd5e1;
  border-radius: 14px;
  cursor: pointer;
  overflow: hidden;
  transition: all 0.3s;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #f8fafc;
}
.upload-area:hover { border-color: #4f46e5; background: #f1f5ff; }
.store-image-preview { width: 100%; height: 100%; object-fit: cover; display: block; }
.upload-placeholder { text-align: center; padding: 16px; color: #0f172a; font-weight: 700; }
.upload-text { font-size: 14px; margin-top: 10px; }
.upload-hint { font-size: 12px; color: #94a3b8; margin-top: 4px; }
.image-tips { margin-top: 10px; }
.selected-text { margin-top: 8px; font-size: 12px; color: #94a3b8; }
.input-hint { margin-left: 10px; color: #94a3b8; font-size: 12px; }

/* 对话框 */
:deep(.el-dialog.dialog-modern) {
  border-radius: 16px;
  box-shadow: 0 24px 70px rgba(15, 23, 42, 0.2);
}
:deep(.el-dialog__header) { padding-bottom: 8px; }
:deep(.el-dialog__body) { padding-top: 6px; }

@media (max-width: 768px) {
  .store-list { padding: 12px; }
  .page-header { flex-direction: column; align-items: stretch; gap: 12px; }
  .page-header h2 { font-size: 20px; }
  .header-actions { width: 100%; }
  .header-actions .el-button { flex: 1; }
  :deep(.el-dialog) { width: 95% !important; margin: 20px auto !important; }
  .map-container { height: 250px !important; }
  :deep(.el-form-item__label) { width: 80px !important; }
}
</style>
