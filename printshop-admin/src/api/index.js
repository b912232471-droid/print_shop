import request from '@/utils/request'

// 订单相关
export const orderApi = {
  // 获取所有订单
  getAll() {
    return request.get('/order/')
  },
  // 获取订单详情
  getById(id) {
    return request.get(`/order/${id}`)
  },
  // 更新订单状态
  updateStatus(orderId, status, fetchCode = '') {
    return request.post(`/order/${orderId}/status`, null, {
      params: { status, fetchCode }
    })
  },
  // 按状态获取订单
  getByStatus(userId, status) {
    return request.get(`/order/user/${userId}/status/${status}`)
  },
  // 删除订单
  deleteOrder(orderId) {
    return request.delete(`/order/${orderId}`)
  }
}

// 服务相关
export const serviceApi = {
  getAll() {
    return request.get('/service/')
  },
  getById(id) {
    return request.get(`/service/${id}`)
  },
  create(data) {
    return request.post('/service/', data)
  },
  update(data) {
    return request.put('/service/', data)
  },
  delete(id) {
    return request.delete(`/service/${id}`)
  }
}

// 用户相关
export const userApi = {
  getAll() {
    return request.get('/user/')
  },
  getById(id) {
    return request.get(`/user/${id}`)
  },
  delete(id) {
    return request.delete(`/user/${id}`)
  }
}

// 文件相关
export const fileApi = {
  getByOrderId(orderId) {
    return request.get(`/file/order/${orderId}`)
  },
  // 获取文件下载URL（使用专门的下载接口）
  getDownloadUrl(fileUrl, fileId) {
    // 如果有 fileId，使用下载接口
    if (fileId) {
      return `/api/file/download/${fileId}`
    }
    // 否则使用静态资源路径（兼容旧数据）
    return `/api${fileUrl}`
  }
}

// 店铺相关
export const storeApi = {
  getAll() {
    return request.get('/store/')
  },
  getById(id) {
    return request.get(`/store/${id}`)
  },
  getActive() {
    return request.get('/store/active')
  },
  create(data) {
    return request.post('/store/', data)
  },
  update(data) {
    return request.put('/store/', data)
  },
  delete(id) {
    return request.delete(`/store/${id}`)
  }
}

// 管理员相关
export const adminApi = {
  login(username, password) {
    return request.post('/admin/login', { username, password })
  },
  register(data) {
    return request.post('/admin/register', data)
  },
  getAll() {
    return request.get('/admin/')
  },
  getById(id) {
    return request.get(`/admin/${id}`)
  },
  update(data) {
    return request.put('/admin/', data)
  },
  delete(id) {
    return request.delete(`/admin/${id}`)
  },
  changePassword(id, oldPassword, newPassword) {
    return request.post('/admin/change-password', { id, oldPassword, newPassword })
  }
}