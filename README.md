## 🖨️ Print Shop (打印店综合服务平台)

这是一个完整的打印店O2O（线上到线下）综合服务系统，包含了面向用户的**微信小程序**、面向店家的**PC端后台管理系统**，以及提供支撑的**Java后端服务**。该项目旨在帮助传统打印店实现数字化运营，提供在线服务预览、网点导航、在线下单及特色功能（如去水印）等一站式服务。

## ✨ 系统架构与技术栈

项目采用前后端分离架构，分为三个主要工程：

### 1. 微信小程序端 (`miniprogram-1`)
面向普通用户的移动端入口，提供便捷的打印与查询服务。
* **开发框架**: 微信原生小程序
* **核心功能**:
  * 🏠 **首页/服务**: 浏览打印店提供的各类服务项
  * 📍 **网点导航**: 基于用户地理位置 (`scope.userLocation`) 查找并导航至最近的打印店门店
  * 📝 **订单管理**: 在线下单、查看订单状态及历史订单详情
  * 👤 **个人中心**: 用户资料管理与个人设置
  * 💧 **特色工具**: 图片去水印功能

### 2. 后台管理端 (`printshop-admin`)
面向店长和管理员的PC端业务管理后台。
* **开发框架**: Vue 3 + Vite
* **UI 组件库**: Element Plus
* **网络请求**: Axios
* **路由管理**: Vue Router 4

### 3. 服务端 (`backend/printshop`)
为小程序和管理后台提供统一的 RESTful API 接口。
* **核心框架**: Spring Boot 3.5.6 (Java 17)
* **持久层框架**: MyBatis (MyBatis-Spring-Boot-Starter 3.0.5)
* **数据库**: MySQL 8.x
* **其他特性**: Lombok、最大10MB的单文件/请求上传限制

---

## 📁 目录结构

```text
├── backend/printshop/      # Java Spring Boot 后端项目
│   ├── src/main/java       # 业务代码 (Controller, Service, Entity, Mapper 等)
│   ├── src/main/resources  # 配置文件 (application.properties, MyBatis XML等)
│   └── pom.xml             # Maven 依赖配置
├── printshop-admin/        # Vue 3 后台管理前端项目
│   ├── src/                # 前端业务代码 (Views, Components, API, Router等)
│   ├── package.json        # Npm 依赖与脚本
│   └── vite.config.js      # Vite 构建配置
└── miniprogram-1/          # 微信小程序端项目
    ├── pages/              # 小程序页面 (index, booking, orders, location等)
    ├── app.js/json/wxss    # 小程序全局配置
    └── project.config.json # 开发者工具配置
```

---

## 🚀 快速开始

### 环境准备
* **JDK**: 17 及以上
* **Node.js**: 16.x 及以上 (推荐 18+)
* **数据库**: MySQL 8.x
* **开发工具**: IntelliJ IDEA / VS Code / 微信开发者工具

### 1. 后端服务运行
1. 进入 MySQL 数据库，创建项目所需的数据库（需根据 `print_shop.sql` 或建表语句初始化数据）。
2. 进入后端配置目录 `backend/printshop/src/main/resources/application.properties`，修改数据库连接信息：
   ```properties
   spring.datasource.url=jdbc:mysql://localhost:3306/您的数据库名?serverTimezone=Asia/Shanghai&useSSL=false&characterEncoding=UTF-8
   spring.datasource.username=您的数据库账号
   spring.datasource.password=您的数据库密码
   ```
3. (可选) 配置去水印第三方 API 的密钥（如果需要使用此功能）：
   ```properties
   watermark.app-id=您的APP_ID
   watermark.app-secret=您的APP_SECRET
   ```
4. 使用 Maven 编译并启动 Spring Boot 服务（默认端口为 `8088`）：
   ```bash
   cd backend/printshop
   mvn clean install
   mvn spring-boot:run
   ```

### 2. 后台管理系统运行
1. 进入前端工程目录：
   ```bash
   cd printshop-admin
   ```
2. 安装依赖：
   ```bash
   npm install
   ```
3. 启动开发服务器：
   ```bash
   npm run dev
   ```
4. 浏览器访问 Vite 提供的本地地址即可预览（通常为 `http://localhost:5173`）。打包部署可执行 `npm run build`。

### 3. 微信小程序运行
1. 下载并安装 [微信开发者工具](https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html)。
2. 打开微信开发者工具，选择 **“导入项目”**。
3. 将项目目录指向 `miniprogram-1` 文件夹。
4. 填入你的小程序 AppID（或使用测试号）。
5. 编译运行即可在模拟器中查看效果。注意：需要授予位置权限以体验“网点”功能。

---

## ⚙️ 核心配置说明

* **跨域与编码**: 后端已强制开启 UTF-8 编码，Tomcat URI 编码为 UTF-8。
* **文件上传**: 默认支持最大 10MB 的文件上传，若业务涉及大文件打印（如大型海报、长篇PDF），请在 `application.properties` 中调大 `spring.servlet.multipart.max-file-size` 和 `max-request-size` 的值。
* **去水印服务**: 集成了 `https://gateway.diadi.cn` 的外部去水印接口，超时时间默认设置为 20000ms（20秒）。

---

## 📞 联系方式

如果你对这个项目有任何问题、建议，或者探讨技术交流与合作，欢迎通过以下方式联系我：

* **Email**: [3560568481@qq.com]
* **WeChat**: [Lhg80808] (添加时请备注“GitHub PrintShop项目”)
