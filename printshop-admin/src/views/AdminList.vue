<template>
  <div class="admin-list">
    <div class="page-header">
      <h2>管理员管理</h2>
      <el-button type="primary" @click="showRegisterDialog" class="btn-gradient">
        <el-icon><Plus /></el-icon>
        添加管理员
      </el-button>
    </div>

    <!-- 管理员列表 -->
    <el-table :data="admins" stripe v-loading="loading" class="modern-table" style="width: 100%">
      <el-table-column prop="id" label="ID" width="60" />
      <el-table-column prop="username" label="用户名" width="120" />
      <el-table-column prop="realName" label="真实姓名" width="120">
        <template #default="{ row }">
          {{ row.realName || '未设置' }}
        </template>
      </el-table-column>
      <el-table-column prop="phone" label="手机号" width="130" />
      <el-table-column prop="email" label="邮箱" min-width="180" />
      <el-table-column label="角色" width="120">
        <template #default="{ row }">
          <el-tag :type="getRoleType(row.role)" class="modern-tag" effect="light" round>
            {{ getRoleText(row.role) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="状态" width="80">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'danger'" class="modern-tag" effect="light" round>
            {{ row.status === 1 ? '启用' : '停用' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="lastLoginTime" label="最后登录" width="180" />
      <el-table-column label="操作" width="250" fixed="right">
        <template #default="{ row }">
          <el-button size="small" @click="editAdmin(row)" :disabled="!canEdit(row)" class="text-btn">
            编辑
          </el-button>
          <el-button size="small" type="warning" @click="changePassword(row)" :disabled="!canChangePassword(row)" class="text-btn">
            改密码
          </el-button>
          <el-button size="small" type="danger" @click="deleteAdmin(row)" :disabled="!canDelete(row)" class="text-btn">
            删除
          </el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 注册/编辑对话框 -->
    <el-dialog
      v-model="dialogVisible"
      :title="isEdit ? '编辑管理员' : '注册新管理员'"
      width="500px"
      class="dialog-modern"
    >
      <el-form :model="form" label-width="100px">
        <el-form-item label="用户名" required>
          <el-input v-model="form.username" :disabled="isEdit" placeholder="登录用户名" />
        </el-form-item>
        <el-form-item label="密码" required v-if="!isEdit">
          <el-input v-model="form.password" type="password" placeholder="登录密码" show-password />
        </el-form-item>
        <el-form-item label="真实姓名">
          <el-input v-model="form.realName" placeholder="可选" />
        </el-form-item>
        <el-form-item label="手机号">
          <el-input v-model="form.phone" placeholder="可选" />
        </el-form-item>
        <el-form-item label="邮箱">
          <el-input v-model="form.email" placeholder="可选" />
        </el-form-item>
        <el-form-item label="角色" required>
          <el-select v-model="form.role" style="width: 100%">
            <el-option label="管理员" value="admin" />
            <el-option label="操作员" value="operator" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio :value="1">启用</el-radio>
            <el-radio :value="0">停用</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>

    <!-- 修改密码对话框 -->
    <el-dialog v-model="passwordDialogVisible" title="修改密码" width="400px" class="dialog-modern">
      <el-form label-width="100px">
        <el-form-item label="旧密码">
          <el-input v-model="passwordForm.oldPassword" type="password" show-password />
        </el-form-item>
        <el-form-item label="新密码">
          <el-input v-model="passwordForm.newPassword" type="password" show-password />
        </el-form-item>
        <el-form-item label="确认密码">
          <el-input v-model="passwordForm.confirmPassword" type="password" show-password />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="passwordDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitPasswordChange">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'
import { adminApi } from '@/api'

const loading = ref(false)
const admins = ref([])
const dialogVisible = ref(false)
const passwordDialogVisible = ref(false)
const isEdit = ref(false)
const currentAdminId = ref(null)
const currentAdminRole = ref('')

const initCurrentAdmin = () => {
  currentAdminId.value = parseInt(localStorage.getItem('admin_id') || '0')
  currentAdminRole.value = localStorage.getItem('admin_role') || ''
  const currentUsername = localStorage.getItem('admin_user') || ''
  console.log('当前登录管理员', { id: currentAdminId.value, username: currentUsername, role: currentAdminRole.value })
}

initCurrentAdmin()

const form = ref({
  id: null,
  username: '',
  password: '',
  realName: '',
  phone: '',
  email: '',
  role: 'admin',
  status: 1
})

const passwordForm = ref({
  id: null,
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

const loadAdmins = async () => {
  loading.value = true
  try {
    admins.value = await adminApi.getAll()
    initCurrentAdmin()
  } catch (error) {
    ElMessage.error('加载失败')
  } finally {
    loading.value = false
  }
}

const canDelete = (row) => {
  if (row.username === 'admin') return false
  if (row.id === currentAdminId.value) return false
  if (currentAdminRole.value === 'operator') return false
  if (currentAdminRole.value === 'admin' && row.role !== 'operator') return false
  return true
}

const canEdit = (row) => {
  if (currentAdminRole.value === 'operator') return false
  if (row.username === 'admin') return false
  if (currentAdminRole.value === 'admin' && row.role !== 'operator') return false
  return true
}

const canChangePassword = (row) => {
  if (row.id === currentAdminId.value) return true
  if (currentAdminRole.value === 'operator') return false
  if (currentAdminRole.value === 'admin' && row.role !== 'operator') return false
  return true
}

const getRoleText = (role) => ({ admin: '管理员', operator: '操作员', superadmin: '超级管理员' }[role] || role)
const getRoleType = (role) => ({ admin: 'primary', operator: 'info', superadmin: 'danger' }[role] || 'info')

const showRegisterDialog = () => {
  isEdit.value = false
  form.value = { id: null, username: '', password: '', realName: '', phone: '', email: '', role: 'admin', status: 1 }
  dialogVisible.value = true
}

const editAdmin = (row) => {
  if (!canEdit(row)) {
    if (currentAdminRole.value === 'operator') ElMessage.warning('操作员无权限编辑管理员信息')
    else if (row.username === 'admin') ElMessage.warning('不能编辑初始管理员账号')
    else if (row.role !== 'operator') ElMessage.warning('管理员仅可编辑操作员账号')
    return
  }
  isEdit.value = true
  form.value = { ...row, password: '' }
  dialogVisible.value = true
}

const changePassword = (row) => {
  if (!canChangePassword(row)) {
    if (currentAdminRole.value === 'operator' && row.id !== currentAdminId.value) {
      ElMessage.warning('操作员仅可修改自己的密码')
    } else if (row.role !== 'operator') {
      ElMessage.warning('管理员仅可修改操作员密码')
    }
    return
  }
  passwordForm.value = { id: row.id, oldPassword: '', newPassword: '', confirmPassword: '' }
  passwordDialogVisible.value = true
}

const deleteAdmin = (row) => {
  if (!canDelete(row)) {
    if (row.id === currentAdminId.value) ElMessage.warning('不能删除自己的账号')
    else if (row.username === 'admin') ElMessage.warning('不能删除初始管理员账号')
    else if (currentAdminRole.value === 'operator') ElMessage.warning('操作员无权限删除管理员')
    else if (currentAdminRole.value === 'admin' && row.role !== 'operator') ElMessage.warning('管理员仅可删除操作员账号')
    return
  }

  ElMessageBox.confirm(`确定删除管理员 "${row.username}" 吗？`, '删除确认', { type: 'warning' })
    .then(async () => {
      try {
        const res = await adminApi.delete(row.id)
        if (res.code === 200 || res.success) {
          ElMessage.success('删除成功')
          loadAdmins()
        } else {
          ElMessage.error(res.message || '删除失败')
        }
      } catch (error) {
        ElMessage.error('删除失败')
      }
    })
    .catch(() => {})
}

const submitForm = async () => {
  if (!form.value.username) {
    ElMessage.warning('请输入用户名')
    return
  }
  if (!isEdit.value && !form.value.password) {
    ElMessage.warning('请输入密码')
    return
  }
  try {
    if (isEdit.value) {
      await adminApi.update(form.value)
      ElMessage.success('更新成功')
    } else {
      const res = await adminApi.register(form.value)
      if (res.code === 200) {
        ElMessage.success('注册成功')
      } else {
        ElMessage.error(res.message)
        return
      }
    }
    dialogVisible.value = false
    loadAdmins()
  } catch (error) {
    ElMessage.error(isEdit.value ? '更新失败' : '注册失败')
  }
}

const submitPasswordChange = async () => {
  if (!passwordForm.value.oldPassword || !passwordForm.value.newPassword) {
    ElMessage.warning('请填写完整')
    return
  }
  if (passwordForm.value.newPassword !== passwordForm.value.confirmPassword) {
    ElMessage.warning('两次密码不一致')
    return
  }
  try {
    const res = await adminApi.changePassword(
      passwordForm.value.id,
      passwordForm.value.oldPassword,
      passwordForm.value.newPassword
    )
    if (res.code === 200) {
      ElMessage.success('密码修改成功')
      passwordDialogVisible.value = false
    } else {
      ElMessage.error(res.message)
    }
  } catch (error) {
    ElMessage.error('修改失败')
  }
}

onMounted(loadAdmins)
</script>

<style scoped>
.admin-list {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --border: #e5e7eb;
  --muted: #6b7280;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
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

/* 对话框柔光 */
:deep(.el-dialog.dialog-modern) {
  border-radius: 16px;
  box-shadow: 0 24px 70px rgba(15, 23, 42, 0.2);
}
:deep(.el-dialog__header) { padding-bottom: 8px; }
:deep(.el-dialog__body) { padding-top: 6px; }
</style>
