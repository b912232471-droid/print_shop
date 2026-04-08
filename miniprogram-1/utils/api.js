// 本地开发：直接请求后端（非云函数模式）
const config = require('./config.js');

function request(url, method = 'GET', data = {}) {
  const apiBase = config.getApiBase();
  
  return new Promise((resolve, reject) => {
    wx.request({
      url: apiBase + url,  // 本地地址
      method: method,
      data: data,
      header: {
        'content-type': 'application/json'
      },
      success(res) {
        console.log('API返回:', res)
        if (res.statusCode === 200) {
          resolve(res.data)
        } else {
          reject(res)
        }
      },
      fail(err) {
        console.error('请求失败:', err)
        wx.showToast({
          title: '网络请求失败',
          icon: 'none'
        })
        reject(err)
      }
    })
  })
}

// 服务项目相关接口
const serviceApi = {
  getAll() {
    return request('/service/')
  },
  getById(id) {
    return request(`/service/${id}`)
  },
  getByCategory(category) {
    return request(`/service/category/${category}`)
  }
}

// 用户相关接口
const userApi = {
  getById(id) {
    return request(`/user/${id}`)
  },
  getByOpenid(openid) {
    return request(`/user/openid/${openid}`)
  },
  create(data) {
    return request('/user/', 'POST', data)
  },
  update(data) {
    return request('/user/', 'PUT', data)
  }
}

// 订单相关接口
const orderApi = {
  getByUserId(userId) {
    return request(`/order/user/${userId}`)
  },
  getById(id) {
    return request(`/order/${id}`)
  },
  create(data) {
    return request('/order/', 'POST', data)
  },
  getByStatus(userId, status) {
    return request(`/order/user/${userId}/status/${status}`)
  },
  // 更新订单状态
  updateStatus(orderId, status, fetchCode = '') {
    return request(`/order/${orderId}/status?status=${status}&fetchCode=${fetchCode}`, 'POST')
  },
  // 获取排队订单数量
  getQueueCount() {
    return request('/order/queue/count')
  },
  // 删除订单
  deleteOrder(orderId) {
    return request(`/order/${orderId}`, 'DELETE')
  }
}

// 店铺相关接口
const storeApi = {
  getAll() {
    return request('/store/')
  },
  getActive() {
    return request('/store/active')
  },
  getById(id) {
    return request(`/store/${id}`)
  }
}

// 去水印相关（前端调用自家后端代理，避免暴露 appSecret）
const watermarkApi = {
  parse(params) {
    // 预期后端代理 GET /watermark/parse?url=...
    return request('/watermark/parse', 'GET', params)
  }
}

// 文件相关接口
const fileApi = {
  getByOrderId(orderId) {
    return request(`/file/order/${orderId}`)
  },
  // 文件上传仍然用原来的方式
  upload(filePath, orderId, originalFileName = '') {
    const uploadUrl = config.getUploadBase() + '/api/file/upload';
    
    return new Promise((resolve, reject) => {
      console.log('====== 开始上传文件 ======')
      console.log('文件路径:', filePath)
      console.log('原始文件名:', originalFileName)
      console.log('订单ID:', orderId)
      console.log('上传URL:', uploadUrl)
      
      wx.uploadFile({
        url: uploadUrl,
        filePath: filePath,
        name: 'file',
        formData: {
          'orderId': orderId,
          'originalFileName': originalFileName  // 传递原始文件名
        },
        success(res) {
          console.log('====== 上传请求返回 ======')
          console.log('状态码:', res.statusCode)
          console.log('返回数据:', res.data)
          
          try {
            const data = JSON.parse(res.data)
            console.log('解析后的数据:', data)
            
            if (data.code === 200) {
              console.log('✅ 文件上传成功!')
              resolve(data)
            } else {
              console.error('❌ 文件上传失败:', data.message)
              reject(data)
            }
          } catch (e) {
            console.error('❌ 解析返回数据失败:', e)
            reject({ code: 500, message: '解析服务器响应失败' })
          }
        },
        fail(err) {
          console.error('====== 上传请求失败 ======')
          console.error('错误信息:', err)
          reject(err)
        }
      })
    })
  }
}

module.exports = {
  serviceApi,
  userApi,
  orderApi,
  fileApi,
  storeApi,
  watermarkApi
}
