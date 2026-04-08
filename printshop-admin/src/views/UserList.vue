<template>
  <div class="user-list">
    <!-- 搜索栏 -->
    <div class="search-bar" :class="{ 'mobile-search': isMobile }">
      <el-input
        v-model="searchKeyword"
        placeholder="搜索用户"
        :style="{ width: isMobile ? '100%' : '300px' }"
        clearable
        class="input-elevated"
      >
        <template #prefix>
          <el-icon><Search /></el-icon>
        </template>
      </el-input>

      <el-button
        type="primary"
        :icon="Refresh"
        @click="loadUsers"
        :loading="loading"
        class="btn-gradient"
      >
        {{ isMobile ? '' : '刷新' }}
      </el-button>
    </div>

    <!-- 桌面表格 -->
    <el-table
      v-if="!isMobile"
      :data="filteredUsers"
      v-loading="loading"
      style="width: 100%; margin-top: 20px"
      class="modern-table"
    >
      <el-table-column prop="id" label="ID" width="80" />
      <el-table-column label="头像" width="100">
        <template #default="{ row }">
          <el-avatar :size="50" :src="row.avatarUrl || fallbackAvatar" />
        </template>
      </el-table-column>
      <el-table-column prop="username" label="昵称" width="150">
        <template #default="{ row }">
          {{ row.username || '未设置' }}
        </template>
      </el-table-column>
      <el-table-column prop="phone" label="手机号" width="150">
        <template #default="{ row }">
          {{ row.phone || '未绑定' }}
        </template>
      </el-table-column>
      <el-table-column prop="registerTime" label="注册时间" min-width="180" />
      <el-table-column label="操作" width="200" fixed="right">
        <template #default="{ row }">
          <el-button type="primary" size="small" @click="viewUserOrders(row)" class="text-btn">
            查看订单
          </el-button>
          <el-button
            type="danger"
            size="small"
            @click="deleteUser(row)"
            :disabled="row.id === 1 || row.username === 'admin'"
            class="text-btn"
          >
            删除
          </el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 移动端卡片 -->
    <div v-if="isMobile" class="mobile-user-list">
      <div
        v-for="(user, idx) in filteredUsers"
        :key="user.id"
        class="user-card soft-card"
        @click="viewUserOrders(user)"
        :style="{ animationDelay: `${0.1 * idx}s` }"
      >
        <div class="user-card-header">
          <el-avatar :size="60" :src="user.avatarUrl || fallbackAvatar" />
          <div class="user-card-info">
            <div class="user-card-name">{{ user.username || '未设置' }}</div>
            <div class="user-card-phone">{{ user.phone || '未绑定' }}</div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Refresh } from '@element-plus/icons-vue'
import { userApi } from '@/api'

const props = defineProps({
  isMobile: {
    type: Boolean,
    default: false
  }
})

const router = useRouter()
const loading = ref(false)
const users = ref([])
const searchKeyword = ref('')
const fallbackAvatar = 'https://cube.elemecdn.com/3/7c/3ea6beec64369c2642b92c6726f1epng.png'

const filteredUsers = computed(() => {
  if (!searchKeyword.value) return users.value
  const keyword = searchKeyword.value.toLowerCase()
  return users.value.filter(user =>
    user.username?.toLowerCase().includes(keyword) ||
    user.phone?.includes(keyword)
  )
})

const getAvatarUrl = (avatarUrl) => {
  if (!avatarUrl) return fallbackAvatar
  if (avatarUrl.includes('aaaab.feiyu666.xyz')) {
    return avatarUrl.replace('https://aaaab.feiyu666.xyz', '')
  }
  if (avatarUrl.startsWith('http')) {
    try {
      const url = new URL(avatarUrl)
      return url.pathname
    } catch {
      return avatarUrl
    }
  }
  if (avatarUrl.startsWith('/api/')) {
    return avatarUrl
  }
  return avatarUrl
}

const loadUsers = async () => {
  loading.value = true
  try {
    const data = await userApi.getAll()
    users.value = data.map(user => ({
      ...user,
      avatarUrl: getAvatarUrl(user.avatarUrl)
    }))
  } catch (error) {
    ElMessage.error('加载失败')
  } finally {
    loading.value = false
  }
}

const viewUserOrders = (user) => {
  router.push({ path: '/orders', query: { userId: user.id } })
}

const deleteUser = async (user) => {
  if (user.id === 1 || user.username === 'admin') {
    ElMessage.warning('无法删除管理员账号')
    return
  }

  try {
    await ElMessageBox.confirm(
      `确定删除用户 "${user.username || '未设置'}" 吗？此操作不可恢复`,
      '警告',
      {
        confirmButtonText: '确定删除',
        cancelButtonText: '取消',
        type: 'warning',
      }
    )

    loading.value = true
    const response = await userApi.delete(user.id)

    if (response.success) {
      ElMessage.success('删除成功')
      loadUsers()
    } else {
      ElMessage.error(response.message || '删除失败')
    }
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadUsers()
})
</script>

<style scoped>
.user-list {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --border: #e5e7eb;
  --muted: #6b7280;
}

.search-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin-bottom: 20px;
}

.mobile-search {
  flex-direction: column;
  align-items: stretch;
}

.mobile-search .el-input {
  width: 100%;
}

.mobile-search .el-button {
  width: 100%;
}

.input-elevated :deep(.el-input__wrapper) {
  border-radius: 12px;
  box-shadow: inset 0 0 0 1px var(--border);
  background: #f9fafb;
  transition: all 0.25s ease;
}

.input-elevated :deep(.el-input__wrapper:hover) {
  box-shadow: inset 0 0 0 1px #d1d5db;
  background: #fff;
}

.input-elevated :deep(.el-input__wrapper.is-focus) {
  box-shadow: inset 0 0 0 2px rgba(79, 70, 229, 0.35), 0 8px 20px rgba(79, 70, 229, 0.14);
  background: #fff;
}

.btn-gradient {
  height: 40px;
  padding: 0 16px;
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

/* 移动端卡片 */
.mobile-user-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
  margin-top: 16px;
  padding-bottom: 40px;
}

.soft-card {
  background: #fff;
  border: 1px solid #e5e7eb;
  border-radius: 16px;
  box-shadow: 0 12px 26px rgba(15, 23, 42, 0.1);
  padding: 16px;
  cursor: pointer;
  animation: slideUp 0.45s cubic-bezier(0.16, 1, 0.3, 1) forwards;
  opacity: 0;
  transition: transform 0.16s ease, box-shadow 0.16s ease;
}

.soft-card:active {
  transform: scale(0.985);
  box-shadow: 0 8px 18px rgba(15, 23, 42, 0.12);
}

.user-card-header {
  display: flex;
  align-items: center;
  gap: 14px;
}

.user-card-info {
  flex: 1;
}

.user-card-name {
  font-size: 17px;
  font-weight: 800;
  color: #0f172a;
  margin-bottom: 4px;
}

.user-card-phone {
  font-size: 14px;
  font-weight: 700;
  color: #6b7280;
}

@keyframes slideUp {
  from { opacity: 0; transform: translateY(12px); }
  to { opacity: 1; transform: translateY(0); }
}
</style>
