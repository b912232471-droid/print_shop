const { orderApi, fileApi, storeApi } = require('../../utils/api.js');
const { formatPrice, truncate } = require('../../utils/formatter.js');
const app = getApp();

Page({
  data: {
    serviceId: 0,
    serviceName: '',
    price: 0,
    count: 1,
    fileName: '',
    filePath: '',
    appointDate: '',
    appointTime: '',
    today: '',
    totalPrice: 0,
    stores: [],              // 店铺列表
    selectedStoreIndex: 0,   // 选中的店铺索引
    selectedStore: {}        // 选中的店铺对象
  },

  onLoad(options) {
    // 获取服务信息
    const { serviceId, serviceName, price } = options;
    const today = this.formatDate(new Date());
    
    this.setData({
      serviceId: parseInt(serviceId),
      serviceName: serviceName,
      price: parseFloat(price),
      today: today,
      totalPrice: parseFloat(price)
    });
    
    // 加载店铺列表
    this.loadStores();
  },

  // 格式化日期
  formatDate(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  },

  // 选择文件
  chooseFile() {
    wx.chooseMessageFile({
      count: 1,
      type: 'file',
      success: (res) => {
        const file = res.tempFiles[0];
        this.setData({
          fileName: file.name,
          filePath: file.path
        });
        wx.showToast({
          title: '文件选择成功',
          icon: 'success'
        });
      },
      fail: (err) => {
        console.error('选择文件失败', err);
        wx.showToast({
          title: '选择文件失败',
          icon: 'none'
        });
      }
    });
  },

  // 减少份数
  decreaseCount() {
    if (this.data.count > 1) {
      const newCount = this.data.count - 1;
      this.setData({
        count: newCount,
        totalPrice: (this.data.price * newCount).toFixed(2)
      });
    }
  },

  // 增加份数
  increaseCount() {
    const newCount = this.data.count + 1;
    this.setData({
      count: newCount,
      totalPrice: (this.data.price * newCount).toFixed(2)
    });
  },

  // 选择日期
  onDateChange(e) {
    this.setData({
      appointDate: e.detail.value
    });
  },

  // 加载店铺列表
  loadStores() {
    storeApi.getActive()
      .then(stores => {
        if (stores && stores.length > 0) {
          // 默认选择第一个店铺
          const defaultIndex = 0;
          this.setData({
            stores: stores,
            selectedStoreIndex: defaultIndex,
            selectedStore: stores[defaultIndex]
          });
        }
      })
      .catch(err => {
        console.error('加载店铺失败', err);
      });
  },

  // 选择店铺
  onStoreChange(e) {
    const index = e.detail.value;
    this.setData({
      selectedStoreIndex: index,
      selectedStore: this.data.stores[index]
    });
  },

  // 选择时间
  onTimeChange(e) {
    this.setData({
      appointTime: e.detail.value
    });
  },

  // 提交订单
  submitOrder() {
    // 验证必填项
    if (!this.data.filePath) {
      wx.showToast({
        title: '请上传文件',
        icon: 'none'
      });
      return;
    }

    if (!this.data.appointDate || !this.data.appointTime) {
      wx.showToast({
        title: '请选择预约时间',
        icon: 'none'
      });
      return;
    }

    wx.showLoading({ title: '提交中...' });

    // 创建订单（排队号和取件码由后端自动生成）
    const orderData = {
      userId: app.globalData.userId,
      serviceId: this.data.serviceId,
      storeId: this.data.selectedStore.id || 5,  // 使用用户选择的店铺ID
      appointTime: `${this.data.appointDate} ${this.data.appointTime}:00`,
      totalPrice: parseFloat(this.data.totalPrice),
      orderStatus: 0
    };

    orderApi.create(orderData)
      .then(orderId => {
        console.log('✅ 订单创建成功，订单ID:', orderId);
        console.log('准备上传文件，文件路径:', this.data.filePath);
        console.log('原始文件名:', this.data.fileName);
        // 订单创建成功后上传文件，传递原始文件名
        return fileApi.upload(this.data.filePath, orderId, this.data.fileName);
      })
      .then(fileRes => {
        console.log('✅ 文件上传成功:', fileRes);
        wx.hideLoading();
        wx.showToast({
          title: '预约成功',
          icon: 'success'
        });
        
        // 跳转到订单列表
        setTimeout(() => {
          wx.switchTab({
            url: '/pages/orders/orders'
          });
        }, 1500);
      })
      .catch(err => {
        console.error('❌ 提交订单失败，详细错误:', err);
        wx.hideLoading();
        wx.showToast({
          title: '提交失败：' + (err.message || JSON.stringify(err)),
          icon: 'none',
          duration: 3000
        });
      });
  }
});