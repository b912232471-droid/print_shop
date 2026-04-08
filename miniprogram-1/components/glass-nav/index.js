Component({
  properties: {
    title: {
      type: String,
      value: ''
    },
    showDots: {
      type: Boolean,
      value: true
    }
  },
  data: {
    statusBarHeight: 20,
    navBodyHeight: 22,
    navHeight: 42
  },
  lifetimes: {
    attached() {
      const info = wx.getWindowInfo ? wx.getWindowInfo() : wx.getSystemInfoSync();
      const statusBarHeight = info.statusBarHeight || 20;
      const screenWidth = info.screenWidth || 375;
      const rpx2px = screenWidth / 750;
      const navBodyPx = 0;
      // 顶部栏可视高度缩减约 50%，并保持与占位高度完全一致，避免遮挡内容
      
      const navHeight = Math.round(statusBarHeight + navBodyPx);
      this.setData({ statusBarHeight, navBodyHeight: navBodyPx, navHeight });
    }
  }
});
