const { watermarkApi } = require('../../utils/api.js');
const config = require('../../utils/config.js');

Page({
  data: {
    urlInput: '',
    isTitle: false,
    loading: false,
    hasResult: false,
    result: {},
    videoList: [],
    imageList: [],
    cover: '',
    text: '',
    platform: '',
    title: '',
    errorMsg: '',
    watermarkEnabled: true
  },

  onLoad() {
    const enabled = config.isWatermarkEnabled();
    this.setData({ watermarkEnabled: enabled });
  },

  onUrlChange(e) {
    this.setData({ urlInput: e.detail.value });
  },

  onTitleSwitch(e) {
    this.setData({ isTitle: e.detail.value });
  },

  handleParse() {
    if (!this.data.watermarkEnabled) {
      wx.showToast({ title: '去水印未启用', icon: 'none' });
      return;
    }
    const url = (this.data.urlInput || '').trim();
    if (!url) {
      wx.showToast({ title: '请粘贴原始链接', icon: 'none' });
      return;
    }

    const params = { url };
    if (this.data.isTitle) params.is_title = 1;

    this.setData({ loading: true, errorMsg: '', hasResult: false });

    watermarkApi.parse(params)
      .then(res => {
        const { code, data, message } = res || {};
        if (code !== 0 || !data) {
          throw new Error(message || '去水印失败');
        }
        this.setData({
          hasResult: true,
          result: data,
          videoList: data.video || [],
          imageList: data.images || [],
          cover: data.cover || '',
          text: data.text || '',
          platform: data.platform || '',
          title: data.title || '',
          loading: false
        });
      })
      .catch(err => {
        console.error('去水印失败', err);
        this.setData({
          loading: false,
          errorMsg: err.message || '去水印失败，请稍后重试'
        });
        wx.showToast({
          title: '去水印失败',
          icon: 'none'
        });
      });
  },

  previewImage(e) {
    const url = e.currentTarget.dataset.url;
    if (!url) return;
    const urls = this.data.imageList.length ? this.data.imageList : [url];
    wx.previewImage({
      current: url,
      urls
    });
  },

  ensureAlbumPermission() {
    return new Promise((resolve) => {
      wx.getSetting({
        success: (res) => {
          const hasAuth = !!res.authSetting['scope.writePhotosAlbum'];
          if (hasAuth) {
            resolve(true);
            return;
          }

          wx.authorize({
            scope: 'scope.writePhotosAlbum',
            success: () => resolve(true),
            fail: () => {
              wx.showModal({
                title: '需要相册权限',
                content: '请在设置中允许保存到相册后重试',
                confirmText: '去设置',
                success: (modalRes) => {
                  if (!modalRes.confirm) {
                    resolve(false);
                    return;
                  }
                  wx.openSetting({
                    success: (settingRes) => {
                      resolve(!!settingRes.authSetting['scope.writePhotosAlbum']);
                    },
                    fail: () => resolve(false)
                  });
                },
                fail: () => resolve(false)
              });
            }
          });
        },
        fail: () => resolve(false)
      });
    });
  },

  downloadFile(url) {
    return new Promise((resolve, reject) => {
      wx.downloadFile({
        url,
        success: (res) => {
          if (res.statusCode === 200 && res.tempFilePath) {
            resolve(res.tempFilePath);
            return;
          }
          reject(new Error('download_failed'));
        },
        fail: reject
      });
    });
  },

  saveToPhotosAlbum(filePath, type) {
    return new Promise((resolve, reject) => {
      if (type === 'video') {
        wx.saveVideoToPhotosAlbum({
          filePath,
          success: resolve,
          fail: reject
        });
        return;
      }

      wx.saveImageToPhotosAlbum({
        filePath,
        success: resolve,
        fail: reject
      });
    });
  },

  async saveToAlbum(url, type) {
    if (!url) return;

    const hasPermission = await this.ensureAlbumPermission();
    if (!hasPermission) {
      wx.showToast({ title: '未获得相册权限', icon: 'none' });
      return;
    }

    wx.showLoading({
      title: type === 'video' ? '保存视频中...' : '保存图片中...',
      mask: true
    });

    try {
      const tempFilePath = await this.downloadFile(url);
      await this.saveToPhotosAlbum(tempFilePath, type);
      wx.hideLoading();
      wx.showToast({
        title: type === 'video' ? '视频已保存到相册' : '图片已保存到相册',
        icon: 'none'
      });
    } catch (err) {
      console.error('保存到相册失败', err);
      wx.hideLoading();
      wx.showToast({
        title: '保存失败，请稍后重试',
        icon: 'none'
      });
    }
  },

  onSaveImage(e) {
    const url = e.currentTarget.dataset.url;
    this.saveToAlbum(url, 'image');
  },

  onSaveVideo(e) {
    const url = e.currentTarget.dataset.url;
    this.saveToAlbum(url, 'video');
  },

  async saveAllImages() {
    const { imageList } = this.data;
    if (!imageList.length) {
      wx.showToast({ title: '暂无图片可保存', icon: 'none' });
      return;
    }

    const hasPermission = await this.ensureAlbumPermission();
    if (!hasPermission) {
      wx.showToast({ title: '未获得相册权限', icon: 'none' });
      return;
    }

    wx.showLoading({
      title: '批量保存中...',
      mask: true
    });

    let successCount = 0;
    for (const url of imageList) {
      try {
        const tempFilePath = await this.downloadFile(url);
        await this.saveToPhotosAlbum(tempFilePath, 'image');
        successCount += 1;
      } catch (err) {
        console.error('单张图片保存失败', err);
      }
    }

    wx.hideLoading();
    wx.showToast({
      title: 'Saved ' + successCount + '/' + imageList.length,
      icon: 'none'
    });
  },

  copyUrl(e) {
    const url = e.currentTarget.dataset.url;
    if (!url) return;
    wx.setClipboardData({
      data: url,
      success: () => {
        wx.showToast({ title: '已复制链接', icon: 'none' });
      }
    });
  },

  copyText() {
    if (!this.data.text) return;
    wx.setClipboardData({
      data: this.data.text,
      success: () => {
        wx.showToast({ title: '文案已复制', icon: 'none' });
      }
    });
  }
});
