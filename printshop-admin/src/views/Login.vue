<template>
  <div class="login-page">
    <div class="login-container">
      <div class="login-card glass-effect">
        <div class="login-badge">Print · Cloud</div>
        <h1 class="login-title">PRINT SHOP</h1>
        <p class="login-subtitle">管理后台登录 · 更快更稳</p>

        <el-form :model="form" class="login-form">
          <el-form-item>
            <el-input
              v-model="form.username"
              placeholder="用户名"
              size="large"
              class="modern-input"
            >
              <template #prefix>
                <el-icon><User /></el-icon>
              </template>
            </el-input>
          </el-form-item>

          <el-form-item>
            <el-input
              v-model="form.password"
              type="password"
              placeholder="密码"
              size="large"
              class="modern-input"
              @keyup.enter="handleLogin"
            >
              <template #prefix>
                <el-icon><Lock /></el-icon>
              </template>
            </el-input>
          </el-form-item>

          <el-button
            type="primary"
            size="large"
            class="login-button"
            @click="handleLogin"
            :loading="loading"
          >
            {{ loading ? '登录中…' : '登录' }}
          </el-button>
        </el-form>

        <div class="login-tip">
          <p>默认账号：admin / 123456</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { adminApi } from '@/api'

const router = useRouter()

const form = ref({
  username: '',
  password: ''
})

const loading = ref(false)

const handleLogin = async () => {
  if (!form.value.username || !form.value.password) {
    ElMessage.warning('请输入用户名和密码')
    return
  }

  loading.value = true

  try {
    const res = await adminApi.login(form.value.username, form.value.password)

    if (res.code === 200) {
      // 保存登录信息
      const admin = res.data
      localStorage.setItem('admin_token', 'token_' + Date.now())
      localStorage.setItem('admin_user', admin.username)
      localStorage.setItem('admin_id', admin.id)
      localStorage.setItem('admin_role', admin.role)

      ElMessage.success('登录成功')
      router.push('/dashboard')
    } else {
      ElMessage.error(res.message || '登录失败')
    }
  } catch (error) {
    console.error('登录失败', error)
    ElMessage.error('登录失败，请检查网络')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
/* 【UI美化部分】全局调色与背景 */
.login-page {
  --primary: #4f46e5;
  --primary-2: #7c3aed;
  --surface: #ffffff;
  --muted: #6b7280;
  --border: #e5e7eb;
  min-height: 100vh;
  background: radial-gradient(circle at 20% 20%, rgba(99, 102, 241, 0.08), transparent 32%),
    radial-gradient(circle at 80% 10%, rgba(124, 58, 237, 0.08), transparent 28%),
    #f7f8fb;
  position: relative;
  overflow: hidden;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 32px 16px;
}

/* 【动画部分】柔和浮动背景网格 */
.login-page::before {
  content: '';
  position: absolute;
  inset: 10% 12%;
  background-image: linear-gradient(rgba(79, 70, 229, 0.08) 1px, transparent 1px),
    linear-gradient(90deg, rgba(79, 70, 229, 0.08) 1px, transparent 1px);
  background-size: 36px 36px;
  border-radius: 32px;
  filter: blur(0.2px);
  opacity: 0.8;
  animation: floatGrid 12s ease-in-out infinite alternate;
}

@keyframes floatGrid {
  from {
    transform: translateY(0) scale(1);
  }
  to {
    transform: translateY(-6px) scale(1.01);
  }
}

.login-container {
  width: 100%;
  max-width: 440px;
  position: relative;
  z-index: 1;
  animation: scaleUp 0.8s cubic-bezier(0.16, 1, 0.3, 1) forwards;
}

/* 【动画部分】卡片入场 */
@keyframes scaleUp {
  0% {
    opacity: 0;
    transform: translateY(18px) scale(0.98);
  }
  100% {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

/* 【UI美化部分】玻璃卡片 */
.glass-effect {
  background: rgba(255, 255, 255, 0.78);
  backdrop-filter: blur(18px);
  -webkit-backdrop-filter: blur(18px);
  border: 1px solid rgba(255, 255, 255, 0.6);
  border-radius: 20px;
  box-shadow: 0 20px 70px rgba(15, 23, 42, 0.08), 0 4px 18px rgba(15, 23, 42, 0.05);
  padding: 42px 36px;
  position: relative;
  overflow: hidden;
}

/* 【UI美化部分】卡片渐变描边 */
.glass-effect::after {
  content: '';
  position: absolute;
  inset: 1px;
  border-radius: 18px;
  padding: 1px;
  background: linear-gradient(135deg, rgba(79, 70, 229, 0.16), rgba(124, 58, 237, 0.12));
  -webkit-mask: linear-gradient(#000, #000) content-box, linear-gradient(#000, #000);
  -webkit-mask-composite: xor;
  mask-composite: exclude;
  pointer-events: none;
}

.login-badge {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 8px 14px;
  border-radius: 999px;
  background: linear-gradient(135deg, rgba(79, 70, 229, 0.12), rgba(124, 58, 237, 0.12));
  color: #4338ca;
  font-weight: 600;
  font-size: 13px;
  letter-spacing: 0.2px;
  margin-bottom: 16px;
  box-shadow: 0 6px 16px rgba(79, 70, 229, 0.12);
}

.login-title {
  font-size: 32px;
  font-weight: 800;
  color: #0f172a;
  text-align: center;
  margin-bottom: 6px;
  letter-spacing: -0.4px;
}

.login-subtitle {
  font-size: 15px;
  font-weight: 500;
  color: var(--muted);
  text-align: center;
  margin-bottom: 32px;
}

.login-form {
  margin-bottom: 16px;
}

/* 【UI美化部分】表单输入态 */
:deep(.modern-input .el-input__wrapper) {
  border-radius: 14px;
  box-shadow: 0 0 0 1px var(--border) inset;
  background-color: #f9fafb;
  padding: 10px 16px;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

:deep(.modern-input .el-input__prefix) {
  color: #9ca3af;
}

:deep(.modern-input .el-input__wrapper:hover) {
  box-shadow: 0 0 0 1px #d1d5db inset;
  background-color: #ffffff;
}

:deep(.modern-input .el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 2px rgba(79, 70, 229, 0.4) inset, 0 8px 20px rgba(79, 70, 229, 0.12);
  background-color: #ffffff;
}

/* 【动画部分】按钮涟漪与浮动 */
.login-button {
  width: 100%;
  height: 50px;
  font-size: 16px;
  font-weight: 700;
  border-radius: 14px;
  background: linear-gradient(120deg, var(--primary) 0%, var(--primary-2) 100%);
  border: none;
  color: #ffffff;
  box-shadow: 0 12px 30px rgba(79, 70, 229, 0.35);
  transition: transform 0.25s cubic-bezier(0.16, 1, 0.3, 1), box-shadow 0.25s ease, filter 0.25s ease;
  position: relative;
  overflow: hidden;
}

.login-button::after {
  content: '';
  position: absolute;
  inset: -40%;
  background: radial-gradient(circle, rgba(255, 255, 255, 0.35), transparent 55%);
  transform: scale(0);
  opacity: 0;
  transition: transform 0.45s ease, opacity 0.45s ease;
}

.login-button:hover,
.login-button:focus {
  transform: translateY(-2px);
  box-shadow: 0 16px 38px rgba(79, 70, 229, 0.4);
}

.login-button:active {
  transform: translateY(1px) scale(0.99);
  box-shadow: 0 6px 18px rgba(79, 70, 229, 0.32);
}

.login-button:active::after {
  transform: scale(1);
  opacity: 1;
}

.login-tip {
  text-align: center;
  margin-top: 18px;
}

.login-tip p {
  font-size: 13px;
  color: #94a3b8;
  font-weight: 600;
}

/* 【UI美化部分】自适应 */
@media (max-width: 768px) {
  .glass-effect {
    padding: 32px 24px;
  }
  .login-title {
    font-size: 28px;
  }
}
</style>
