<template>
  <el-container class="layout-container">
    <!-- 侧边栏（桌面端） -->
    <el-aside width="240px" class="sidebar modern-sidebar desktop-only" v-if="!isMobile">
      <div class="logo">
        <h2>PRINT&nbsp;SHOP</h2>
      </div>
      <el-menu
        :default-active="activeMenu"
        router
        background-color="transparent"
        text-color="#4b5563"
        active-text-color="#4f46e5"
        class="modern-menu"
      >
        <el-menu-item index="/dashboard">
          <el-icon><DataBoard /></el-icon>
          <span>仪表盘</span>
        </el-menu-item>
        <el-menu-item index="/orders">
          <el-icon><Document /></el-icon>
          <span>订单管理</span>
        </el-menu-item>
        <el-menu-item index="/services">
          <el-icon><Grid /></el-icon>
          <span>服务管理</span>
        </el-menu-item>
        <el-menu-item index="/users">
          <el-icon><User /></el-icon>
          <span>用户管理</span>
        </el-menu-item>
        <el-menu-item index="/stores">
          <el-icon><Location /></el-icon>
          <span>门店管理</span>
        </el-menu-item>
        <el-menu-item index="/admins">
          <el-icon><User /></el-icon>
          <span>系统管理员</span>
        </el-menu-item>
      </el-menu>
    </el-aside>

    <!-- 主内容区域 -->
    <el-container class="main-wrapper">
      <el-header class="header glass-header" :class="{ 'mobile-header': isMobile }">
        <div class="header-left">
          <span class="page-title">{{ pageTitle }}</span>
        </div>
        <div class="header-right">
          <div class="user-profile" v-if="!isMobile">
            <el-icon class="mr-1"><User /></el-icon>
            <span class="username">{{ username }}</span>
          </div>
          <el-button class="action-btn" size="small" @click="showChangePasswordDialog" v-if="!isMobile">
            修改密码
          </el-button>
          <el-button class="action-btn-danger" size="small" @click="handleLogout">
            退出
          </el-button>
        </div>
      </el-header>

      <el-main class="main-content" :class="{ 'mobile-content': isMobile }">
        <router-view v-slot="{ Component }">
          <transition name="fade-slide" mode="out-in">
            <component :is="Component" :is-mobile="isMobile" />
          </transition>
        </router-view>
      </el-main>
    </el-container>

    <!-- 底部导航（移动端） -->
    <div class="mobile-tabbar glass-tabbar" v-if="isMobile">
      <div class="tabbar-item" :class="{ active: activeMenu === '/dashboard' }" @click="$router.push('/dashboard')">
        <el-icon size="22"><DataBoard /></el-icon>
        <span>首页</span>
      </div>
      <div class="tabbar-item" :class="{ active: activeMenu === '/orders' }" @click="$router.push('/orders')">
        <el-icon size="22"><Document /></el-icon>
        <span>订单</span>
      </div>
      <div class="tabbar-item" :class="{ active: activeMenu === '/services' }" @click="$router.push('/services')">
        <el-icon size="22"><Grid /></el-icon>
        <span>服务</span>
      </div>
      <div class="tabbar-item" :class="{ active: activeMenu === '/users' }" @click="$router.push('/users')">
        <el-icon size="22"><User /></el-icon>
        <span>用户</span>
      </div>
      <div class="tabbar-item" :class="{ active: activeMenu === '/stores' }" @click="$router.push('/stores')">
        <el-icon size="22"><Location /></el-icon>
        <span>门店</span>
      </div>
    </div>
  </el-container>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessageBox, ElMessage } from 'element-plus'
import { adminApi } from '@/api'

const router = useRouter()
const route = useRoute()

const username = ref(localStorage.getItem('admin_user') || 'Admin')
const isMobile = ref(false)

const checkMobile = () => {
  isMobile.value = window.innerWidth <= 768
}

onMounted(() => {
  checkMobile()
  window.addEventListener('resize', checkMobile)
})

onUnmounted(() => {
  window.removeEventListener('resize', checkMobile)
})

const activeMenu = computed(() => {
  const path = route.path
  if (path.startsWith('/orders')) return '/orders'
  return path
})

const pageTitle = computed(() => route.meta.title || '管理后台')

const showChangePasswordDialog = () => {
  ElMessageBox.prompt('请输入新密码（至少 6 位）', '修改密码', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    inputType: 'password',
    inputPlaceholder: '新密码'
  }).then(async ({ value }) => {
    if (!value || value.length < 6) {
      ElMessage.warning('密码至少 6 位')
      return
    }
    // 业务逻辑保持不变：此处仅提示，真实接口由后端实现
    ElMessage.success('密码已更新为：' + value)
    ElMessage.info('演示模式：请在真实环境中调用接口完成更新')
  }).catch(() => {})
}

const handleLogout = () => {
  ElMessageBox.confirm('确定要退出登录吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    localStorage.removeItem('admin_token')
    localStorage.removeItem('admin_user')
    router.push('/login')
  })
}
</script>

<style scoped>
.layout-container {
  height: 100vh;
  background: radial-gradient(circle at 15% 20%, rgba(79, 70, 229, 0.08), transparent 30%),
    radial-gradient(circle at 85% 10%, rgba(124, 58, 237, 0.08), transparent 26%),
    linear-gradient(180deg, #f8fafc 0%, #eef2f7 100%);
  font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
}

.main-wrapper {
  background: transparent;
}

/* 侧边栏 */
.modern-sidebar {
  background: rgba(255, 255, 255, 0.92);
  backdrop-filter: blur(18px);
  -webkit-backdrop-filter: blur(18px);
  border-right: 1px solid rgba(0, 0, 0, 0.04);
  box-shadow: 8px 0 24px rgba(15, 23, 42, 0.06);
  display: flex;
  flex-direction: column;
  z-index: 10;
}

.modern-menu {
  border-right: none;
  padding: 12px 0;
}

.modern-menu :deep(.el-menu-item) {
  height: 50px;
  line-height: 50px;
  margin: 4px 16px;
  border-radius: 12px;
  font-weight: 600;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  color: #6b7280;
}

.modern-menu :deep(.el-menu-item:hover) {
  background-color: rgba(79, 70, 229, 0.08) !important;
  color: #4f46e5 !important;
  transform: translateX(4px);
}

.modern-menu :deep(.el-menu-item.is-active) {
  background-color: rgba(79, 70, 229, 0.1) !important;
  color: #4f46e5 !important;
  font-weight: 700;
}

.sidebar .logo {
  height: 72px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-bottom: 1px solid rgba(0, 0, 0, 0.04);
}

.sidebar .logo h2 {
  margin: 0;
  font-size: 22px;
  font-weight: 800;
  background: linear-gradient(135deg, #4f46e5 0%, #3b82f6 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  letter-spacing: -0.4px;
}

/* 顶部栏 */
.glass-header {
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(14px);
  -webkit-backdrop-filter: blur(14px);
  border-radius: 18px;
  box-shadow: 0 10px 30px rgba(15, 23, 42, 0.08);
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0 24px;
  margin: 16px 24px;
  height: 68px !important;
  z-index: 5;
}

.mobile-header {
  margin: 12px 16px 0 16px;
  height: 58px !important;
  border-radius: 14px;
}

.header-left .page-title {
  font-size: 18px;
  font-weight: 800;
  color: #111827;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 14px;
}

.user-profile {
  display: flex;
  align-items: center;
  color: #4b5563;
  font-weight: 600;
  font-size: 14px;
  padding: 6px 12px;
  background: #f3f4f6;
  border-radius: 20px;
}

.action-btn {
  border-radius: 10px !important;
  border: 1px solid #e5e7eb !important;
  color: #4b5563 !important;
  transition: all 0.2s !important;
}
.action-btn:hover {
  background: #f9fafb !important;
  color: #111827 !important;
  border-color: #d1d5db !important;
  transform: translateY(-1px);
}

.action-btn-danger {
  border-radius: 10px !important;
  background: linear-gradient(135deg, rgba(239, 68, 68, 0.12), rgba(248, 113, 113, 0.12)) !important;
  color: #ef4444 !important;
  border: 1px solid rgba(239, 68, 68, 0.18) !important;
  transition: all 0.2s !important;
}
.action-btn-danger:hover {
  background: #ef4444 !important;
  color: #ffffff !important;
  transform: translateY(-1px);
  box-shadow: 0 6px 14px rgba(239, 68, 68, 0.22);
}

/* 主内容 */
.main-content {
  padding: 0 24px 24px 24px;
  overflow-y: auto;
  position: relative;
}
.mobile-content {
  padding: 0 16px 100px 16px;
}

/* 页面切换动画 */
.fade-slide-enter-active,
.fade-slide-leave-active {
  transition: all 0.4s cubic-bezier(0.16, 1, 0.3, 1);
}
.fade-slide-enter-from {
  opacity: 0;
  transform: translateY(10px) scale(0.99);
}
.fade-slide-leave-to {
  opacity: 0;
  transform: translateY(-10px) scale(0.99);
}

/* 移动端 Tabbar */
.glass-tabbar {
  position: fixed;
  bottom: 16px;
  left: 16px;
  right: 16px;
  height: 64px;
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border-radius: 24px;
  display: flex;
  justify-content: space-around;
  align-items: center;
  z-index: 1000;
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.08), 0 1px 2px rgba(0, 0, 0, 0.04);
  padding: 0 8px;
}
.tabbar-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 4px;
  padding: 8px 0;
  cursor: pointer;
  transition: all 0.25s cubic-bezier(0.4, 0, 0.2, 1);
  color: #9ca3af;
  border-radius: 16px;
}
.tabbar-item:active { transform: scale(0.94); }
.tabbar-item.active { color: #4f46e5; }
.tabbar-item.active span { font-weight: 700; }
.tabbar-item span { font-size: 11px; font-weight: 500; transition: all 0.2s ease; }

/* 响应式 */
@media (max-width: 768px) {
  .desktop-only { display: none !important; }
}
@media (min-width: 769px) {
  .mobile-tabbar { display: none !important; }
}
</style>
