const { orderApi, fileApi } = require('../../utils/api.js');

Page({

  

  data: {
    orderId: 0,
    order: {},
    files: [],
    statusText: ['待处理', '打印中', '待取件', '已完成', '已取消'],
    statusDesc: [
      '您的订单正在等待处理',
      '正在为您打印文件',
      '打印完成，请尽快取件',
      '订单已完成',
      '订单已取消'
    ],
    statusClass: ['status-pending', 'status-processing', 'status-ready', 'status-completed', 'status-cancelled']
  },

  onLoad(options) {
    const orderId = parseInt(options.id);
    this.setData({ orderId });
    this.loadOrderDetail();
  },

  // 加载订单详情
  loadOrderDetail() {
    wx.showLoading({ title: '加载中...' });
    
    Promise.all([
      orderApi.getById(this.data.orderId),
      fileApi.getByOrderId(this.data.orderId)
    ])
      .then(([order, files]) => {
        this.setData({
          order: order,
          files: files
        });
        wx.hideLoading();
      })
      .catch(err => {
        console.error('加载订单详情失败', err);
        wx.hideLoading();
        wx.showToast({
          title: '加载失败',
          icon: 'none'
        });
      });
  },

  // 联系客服
  contactService() {
    wx.showModal({
      title: '联系客服',
      content: '客服电话：400-123-4567\n工作时间：9:00-18:00',
      showCancel: false
    });
  },

  // 取消订单
  cancelOrder() {
    wx.showModal({
      title: '确认取消',
      content: '确定要取消这个订单吗？',
      success: (res) => {
        if (res.confirm) {
          wx.showLoading({ title: '取消中...' });
          
          // 调用取消订单API（将状态更新为4-已取消）
          const { orderApi } = require('../../utils/api.js');
          orderApi.updateStatus(this.data.orderId, 4)
            .then(() => {
              wx.hideLoading();
              wx.showToast({
                title: '订单已取消',
                icon: 'success'
              });
              
              // 刷新订单详情
              setTimeout(() => {
                this.loadOrderDetail();
              }, 1500);
            })
            .catch(err => {
              console.error('取消订单失败', err);
              wx.hideLoading();
              wx.showToast({
                title: '取消失败，请重试',
                icon: 'none'
              });
            });
        }
      }
    });
  },

  // 预览文件
  previewFile(e) {
    const config = require('../../utils/config.js');
    let fileUrl = e.currentTarget.dataset.url;
    const fileName = e.currentTarget.dataset.name;
    
    // 拼接完整URL
    if (fileUrl.startsWith('/files/')) {
      // 将 /files/xxx 转换为完整URL
      fileUrl = config.getUploadBase() + '/api' + fileUrl;
    }
    
    console.log('预览文件:', fileName, fileUrl);
    
    // 获取文件扩展名
    const ext = fileName.substring(fileName.lastIndexOf('.')).toLowerCase();
    
    // 图片类型直接预览
    if (['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'].includes(ext)) {
      wx.previewImage({
        urls: [fileUrl],
        current: fileUrl
      });
      return;
    }
    
    // 文档类型需要下载后预览
    wx.showLoading({ title: '加载中...' });
    
    wx.downloadFile({
      url: fileUrl,
      success: (res) => {
        wx.hideLoading();
        
        if (res.statusCode === 200) {
          const filePath = res.tempFilePath;
          
          // 打开文档
          wx.openDocument({
            filePath: filePath,
            fileType: ext.substring(1), // 去掉点号
            success: () => {
              console.log('文件打开成功');
            },
            fail: (err) => {
              console.error('打开文件失败', err);
              wx.showModal({
                title: '无法预览',
                content: '该文件格式暂不支持预览，请在电脑上查看',
                showCancel: false
              });
            }
          });
        } else {
          wx.showToast({
            title: '下载失败',
            icon: 'none'
          });
        }
      },
      fail: (err) => {
        wx.hideLoading();
        console.error('下载文件失败', err);
        wx.showToast({
          title: '下载失败',
          icon: 'none'
        });
      }
    });
  }
});