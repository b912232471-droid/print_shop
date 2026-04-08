const { serviceApi } = require('../../utils/api.js');

Page({
  data: {
    category: '',
    categoryName: '',
    services: [],
    categoryEmoji: {
      '论文': '📚',
      '照片': '📷',
      '证件照': '🎫',
      '复印': '🖨️'
    }
  },

  constants: {
    WATERMARK_SERVICE_NAME: '在线去水印',
    REPLACED_SERVICE_NAME: '装订覆膜'
  },

  onLoad(options) {
    const category = options.category || '论文';
    this.setData({
      category,
      categoryName: category
    });

    wx.setNavigationBarTitle({
      title: category + '服务'
    });

    this.loadServices();
  },

  loadServices() {
    wx.showLoading({ title: '加载中...' });

    serviceApi.getByCategory(this.data.category)
      .then(res => {
        // 将“装订覆膜”替换为“在线去水印”，并标记为新入口
        const normalized = res.map(item => {
          if (item.name === this.constants.REPLACED_SERVICE_NAME) {
            return {
              ...item,
              name: this.constants.WATERMARK_SERVICE_NAME,
              description: '粘贴链接，一键去水印',
              isWatermark: true
            };
          }
          if (item.name === this.constants.WATERMARK_SERVICE_NAME) {
            return {
              ...item,
              description: item.description || '粘贴链接，一键去水印',
              isWatermark: true
            };
          }
          return item;
        }).filter(item => item.name !== this.constants.REPLACED_SERVICE_NAME || item.isWatermark);

        this.setData({ services: normalized });
        wx.hideLoading();

        if (normalized.length === 0) {
          wx.showToast({
            title: '该分类暂无服务',
            icon: 'none'
          });
        }
      })
      .catch(err => {
        console.error('加载服务失败', err);
        wx.hideLoading();
        wx.showToast({
          title: '加载失败',
          icon: 'none'
        });
      });
  },

  goBooking(e) {
    const service = e.currentTarget.dataset.service;
    if (service.isWatermark) {
      wx.navigateTo({
        url: '/pages/watermark/watermark'
      });
      return;
    }
    wx.navigateTo({
      url: `/pages/booking/booking?serviceId=${service.id}&serviceName=${service.name}&price=${service.price}`
    });
  },

  onPullDownRefresh() {
    this.loadServices();
    wx.stopPullDownRefresh();
  }
});
