const config = require('./utils/config.js');

App({
  onLaunch() {
    // 服务器模式：使用云开发
    if (wx.cloud) {
      wx.cloud.init({
        traceUser: true
      })
      console.log('云开发初始化成功')
    }
    
    console.log('小程序启动 - 服务器模式')
    console.log('API地址:', config.getApiBase())
    this.initUser()
  },
  
  globalData: {
    apiBase: config.getApiBase(),  // 自动切换本地/服务器
    userInfo: null,
    userId: null,
    openid: null,
    orderFilterTab: null,  // 用于跨页面传递订单筛选tab索引
    nearestStoreId: null   // 最近的店铺ID（预约时使用）
  },
  
  initUser() {
    // 1. 先检查本地缓存
    const userId = wx.getStorageSync('userId')
    const openid = wx.getStorageSync('openid')
    const userInfo = wx.getStorageSync('userInfo')
    
    if (userId && openid) {
      console.log('从缓存加载用户信息', userId, openid)
      this.globalData.userId = userId
      this.globalData.openid = openid
      this.globalData.userInfo = userInfo
    } else {
      // 2. 没有缓存，进行微信登录
      console.log('开始微信登录流程')
      this.wxLogin()
    }
  },
  
  // 微信登录
  wxLogin() {
    wx.login({
      success: (res) => {
        if (res.code) {
          console.log('获取到code:', res.code)
          // 将code发送到后端换取openid
          this.getOpenId(res.code)
        } else {
          console.error('微信登录失败', res)
          // 登录失败，使用临时用户ID
          this.useTempUser()
        }
      },
      fail: (err) => {
        console.error('wx.login调用失败', err)
        this.useTempUser()
      }
    })
  },
  
  // 获取OpenID（通过后端）
  getOpenId(code) {
    const { userApi } = require('./utils/api.js')
    
    // 使用统一配置的API地址
    wx.request({
      url: config.getApiBase() + '/wx/login?code=' + code,
      method: 'GET',
      success: (res) => {
        if (res.data && res.data.success && res.data.openid) {
          const openid = res.data.openid
          console.log('✅ 微信登录成功，OpenID:', openid)
          
          // 根据OpenID查询或创建用户
          userApi.getByOpenid(openid)
            .then(user => {
              if (user && user.id) {
                console.log('用户登录成功，ID:', user.id)
                this.setUserInfo(user.id, openid, user)
              } else {
                console.log('创建新用户')
                this.createNewUser(openid)
              }
            })
            .catch(err => {
              console.error('查询用户失败', err)
              this.createNewUser(openid)
            })
        } else {
          console.error('微信接口返回错误，使用模拟方案')
          this.useSimulatedLogin()
        }
      },
      fail: (err) => {
        console.error('微信登录接口调用失败，使用模拟方案', err)
        this.useSimulatedLogin()
      }
    })
  },
  
  // 降级方案：使用模拟登录
  useSimulatedLogin() {
    const { userApi } = require('./utils/api.js')
    
    // 检查是否已有模拟OpenID
    let simulatedOpenId = wx.getStorageSync('simulatedOpenId')
    if (!simulatedOpenId) {
      simulatedOpenId = this.generateSimulatedOpenId()
    }
    
    console.log('使用模拟OpenID:', simulatedOpenId)
    
    // 根据OpenID查询或创建用户
    userApi.getByOpenid(simulatedOpenId)
      .then(user => {
        if (user && user.id) {
          console.log('用户登录成功(模拟)，ID:', user.id)
          this.setUserInfo(user.id, simulatedOpenId, user)
        } else {
          console.log('创建新用户(模拟)')
          this.createNewUser(simulatedOpenId)
        }
      })
      .catch(err => {
        console.error('查询用户失败', err)
        this.createNewUser(simulatedOpenId)
      })
  },
  
  // 生成模拟的OpenID（用于演示，实际应从微信服务器获取）
  generateSimulatedOpenId() {
    const openid = 'sim_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9)
    wx.setStorageSync('simulatedOpenId', openid)
    return openid
  },
  
  // 创建新用户
  createNewUser(openid) {
    const { userApi } = require('./utils/api.js')
    
    const userData = {
      openid: openid,
      username: '微信用户',
      phone: null,
      registerTime: new Date().toISOString().slice(0, 19).replace('T', ' '),
      lastLoginTime: new Date().toISOString().slice(0, 19).replace('T', ' ')
    }
    
    userApi.create(userData)
      .then(userId => {
        console.log('新用户创建成功，ID:', userId)
        return userApi.getById(userId)
      })
      .then(user => {
        this.setUserInfo(user.id, openid, user)
      })
      .catch(err => {
        console.error('创建用户失败', err)
        this.useTempUser()
      })
  },
  
  // 设置用户信息
  setUserInfo(userId, openid, userInfo) {
    this.globalData.userId = userId
    this.globalData.openid = openid
    this.globalData.userInfo = userInfo
    
    wx.setStorageSync('userId', userId)
    wx.setStorageSync('openid', openid)
    wx.setStorageSync('userInfo', userInfo)
    
    console.log('登录完成 - 用户ID:', userId)
  },
  
  // 使用临时用户（降级方案）
  useTempUser() {
    console.log('使用临时用户ID: 1')
    this.globalData.userId = 1
    wx.setStorageSync('userId', 1)
  }
})