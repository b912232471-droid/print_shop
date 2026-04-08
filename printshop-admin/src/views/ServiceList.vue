<template>
  <div class="service-list">
    <div class="page-header">
      <h2>服务管理</h2>
      <el-button type="primary" @click="showAddDialog" class="btn-gradient">
        <el-icon><Plus /></el-icon>
        新增服务
      </el-button>
    </div>

    <!-- 服务卡片列表 -->
    <div class="service-grid">
      <div
        v-for="(service, idx) in services"
        :key="service.id"
        class="service-card glass-card"
        :style="{ animationDelay: `${0.07 * idx}s` }"
      >
        <div class="service-chip">{{ service.category || '未分类' }}</div>
        <h3 class="service-name">{{ service.name }}</h3>
        <p class="service-desc">{{ service.description || '暂无描述' }}</p>
        <div class="service-price">￥{{ service.price }}</div>
        <div class="service-actions">
          <el-button size="small" type="primary" @click="editService(service)" class="text-btn">编辑</el-button>
          <el-button size="small" type="danger" @click="deleteService(service.id)" class="text-btn">删除</el-button>
        </div>
      </div>
    </div>

    <!-- 编辑 / 新增 对话框 -->
    <el-dialog v-model="dialogVisible" :title="isEdit ? '编辑服务' : '新增服务'" width="90%" style="max-width: 520px" class="dialog-modern">
      <el-form :model="form" label-width="90px">
        <el-form-item label="服务名称">
          <el-input v-model="form.name" placeholder="如：A4黑白打印" />
        </el-form-item>
        <el-form-item label="服务分类">
          <el-select v-model="form.category" placeholder="请选择分类" style="width: 100%">
            <el-option label="文件" value="文件" />
            <el-option label="照片" value="照片" />
            <el-option label="证件照" value="证件照" />
            <el-option label="复印" value="复印" />
          </el-select>
        </el-form-item>
        <el-form-item label="价格">
          <el-input v-model.number="form.price" type="number" placeholder="0.20">
            <template #prepend>￥</template>
          </el-input>
        </el-form-item>
        <el-form-item label="描述">
          <el-input v-model="form.description" type="textarea" :rows="3" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="saveService">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import { serviceApi } from '@/api'

const services = ref([])
const dialogVisible = ref(false)
const isEdit = ref(false)
const form = ref({ id: null, name: '', category: '', price: 0, description: '' })

const loadServices = async () => {
  try {
    services.value = await serviceApi.getAll()
  } catch (error) {
    ElMessage.error('加载失败')
  }
}

const showAddDialog = () => {
  isEdit.value = false
  form.value = { id: null, name: '', category: '', price: 0, description: '' }
  dialogVisible.value = true
}

const editService = (service) => {
  isEdit.value = true
  form.value = { ...service }
  dialogVisible.value = true
}

const saveService = async () => {
  if (!form.value.name || !form.value.name.trim()) {
    ElMessage.warning('请输入服务名称')
    return
  }
  if (!form.value.category) {
    ElMessage.warning('请选择服务分类')
    return
  }
  if (form.value.price === null || form.value.price === undefined || form.value.price < 0) {
    ElMessage.warning('请输入有效的价格')
    return
  }
  try {
    let result
    if (isEdit.value) {
      result = await serviceApi.update(form.value)
    } else {
      result = await serviceApi.create(form.value)
    }
    if (result) {
      ElMessage.success('保存成功')
      dialogVisible.value = false
      loadServices()
    }
  } catch (error) {
    ElMessage.error('保存失败: ' + (error.message || '未知错误'))
  }
}

const deleteService = (id) => {
  ElMessageBox.confirm('确定删除该服务吗？', '提示', { type: 'warning' })
    .then(async () => {
      try {
        await serviceApi.delete(id)
        ElMessage.success('删除成功')
        loadServices()
      } catch (error) {
        ElMessage.error('删除失败')
      }
    })
}

onMounted(loadServices)
</script>

<style scoped>
.service-list {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --border: #e5e7eb;
  --muted: #6b7280;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
}

.page-header h2 {
  font-size: 24px;
  font-weight: 900;
  color: #0f172a;
  margin: 0;
}

.btn-gradient {
  border: none;
  border-radius: 12px;
  background: linear-gradient(120deg, var(--primary) 0%, var(--primary-2) 100%);
  box-shadow: 0 10px 24px rgba(79, 70, 229, 0.32);
  transition: transform 0.18s ease, box-shadow 0.18s ease;
}
.btn-gradient:hover { transform: translateY(-1px); box-shadow: 0 14px 28px rgba(79, 70, 229, 0.35); }
.btn-gradient:active { transform: translateY(0); box-shadow: 0 8px 18px rgba(79, 70, 229, 0.28); }

.service-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 18px;
  padding-bottom: 40px;
}

.service-card {
  position: relative;
  padding: 18px;
  border-radius: 16px;
  background: rgba(255, 255, 255, 0.96);
  border: 1px solid rgba(255, 255, 255, 0.7);
  box-shadow: 0 16px 40px rgba(15, 23, 42, 0.08);
  backdrop-filter: blur(12px);
  -webkit-backdrop-filter: blur(12px);
  animation: slideUp 0.45s cubic-bezier(0.16, 1, 0.3, 1) forwards;
  opacity: 0;
}

.service-card::after {
  content: '';
  position: absolute;
  inset: 1px;
  border-radius: 14px;
  padding: 1px;
  background: linear-gradient(135deg, rgba(79, 70, 229, 0.14), rgba(124, 58, 237, 0.12));
  -webkit-mask: linear-gradient(#000, #000) content-box, linear-gradient(#000, #000);
  -webkit-mask-composite: xor;
  mask-composite: exclude;
  pointer-events: none;
}

.service-chip {
  display: inline-flex;
  align-items: center;
  padding: 6px 12px;
  border-radius: 999px;
  background: linear-gradient(135deg, rgba(79, 70, 229, 0.12), rgba(124, 58, 237, 0.12));
  color: #4338ca;
  font-weight: 700;
  font-size: 12px;
  margin-bottom: 12px;
}

.service-name {
  font-size: 18px;
  font-weight: 800;
  color: #0f172a;
  margin: 0 0 8px 0;
}

.service-desc {
  font-size: 14px;
  color: #6b7280;
  margin: 0 0 12px 0;
  min-height: 38px;
}

.service-price {
  font-size: 24px;
  font-weight: 900;
  color: #ef4444;
  margin-bottom: 16px;
}

.service-actions {
  display: flex;
  gap: 10px;
}

.text-btn { font-weight: 700; }

@keyframes slideUp {
  from { opacity: 0; transform: translateY(12px); }
  to { opacity: 1; transform: translateY(0); }
}

/* 对话框柔光 */
:deep(.el-dialog.dialog-modern) {
  border-radius: 16px;
  box-shadow: 0 24px 70px rgba(15, 23, 42, 0.2);
}
:deep(.el-dialog__header) { padding-bottom: 8px; }
:deep(.el-dialog__body) { padding-top: 6px; }

@media (max-width: 768px) {
  .page-header { flex-direction: column; align-items: stretch; gap: 12px; }
  .page-header h2 { font-size: 20px; }
  .btn-gradient { width: 100%; justify-content: center; }
}
</style>
