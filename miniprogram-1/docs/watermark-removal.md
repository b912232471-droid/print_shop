# 小程序「去水印」功能开发说明
更新日期：2026-04-07  
适用范围：`miniprogram-1` 小程序前端；需要配合外部去水印 API 与现有打印后端。

## 1. 背景与目标
- 当前下单流程只支持原文件上传打印，部分用户上传的图片/文档含水印，影响打印效果。
- 目标：在下单前提供一键去水印能力，支持预览与确认，最终将去水印后的文件作为打印源，必要时保留原件回退。
- 成功标准：用户在「预约打印」流程中可完成去水印处理，处理成功率≥95%，失败有可感知的降级提示且仍可继续下单。

## 2. 角色与用户故事
- 终端用户：在预约打印上传文件后，希望一键清理水印，再决定是否提交订单。
- 店员/运营：无需额外操作，但需要在订单详情中看到文件是否经过去水印（方便沟通）。

## 3. 范围与假设
- 范围：小程序端调用第三方去水印服务，得到处理后文件，再通过现有 `fileApi.upload` 上传到打印后端。
- 不做：服务端本地去水印算法实现；批量处理；视频去水印。
- 假设：外部去水印服务提供 HTTPS 上传接口，返回可直接下载的文件 URL（或 base64）；接口有可用的 API Key。

## 4. 业务流程（用户视角）
```mermaid
flowchart TD
  U[用户上传文件] --> A[点击“去水印”]
  A --> B[前端调用外部去水印 API]
  B -->|成功| C[获取处理结果 URL/文件]
  C --> D[前端下载临时文件并预览对比]
  D -->|确认| E[标记“使用去水印版本”]
  E --> F[提交订单→fileApi.upload 上传处理后文件]
  B -->|失败/超时| G[提示失败，可重试或直接用原文件]
```

## 5. 界面与交互改动
- `pages/booking/booking.*`
  - 在文件选择区域新增「去水印」按钮。
  - 去水印处理中：按钮置灰 + loading 文案；可取消。
  - 处理完成：展示对比预览（原图/去水印图切换或左右滑）。
  - 选择开关：`使用去水印版本`（默认开启，若失败则自动回退原文件）。
- `pages/order-detail/order-detail.*`
  - 文件列表增加标识：`去水印` tag。
  - 保留「预览」入口，优先展示去水印版本。
- 如需单独预览页，可新增 `pages/watermark-preview`（待定，视 UI 复杂度而定）。

## 6. 数据与状态
- 新增前端状态字段（示例）：
  - `originalFilePath`, `originalFileName`
  - `processedFilePath`（本地临时文件路径）
  - `processedFileUrl`（外部服务返回的可下载 URL）
  - `isWatermarkProcessing`, `watermarkErrorMsg`
  - `useProcessed`（布尔，提交订单时决定上传哪个文件）
- 订单文件上传逻辑：
  - 若 `useProcessed === true` 且 `processedFilePath` 存在，则调用 `fileApi.upload(processedFilePath, orderId, originalFileName)`。
  - 否则仍上传原文件。
- 后端标记（需要后端配合）：在上传接口增加可选字段 `processed=true`，便于标记来源。

## 7. 外部去水印 API 契约（已提供）
- 基础信息  
  - Base URL：`https://gateway.diadi.cn/api`
  - 认证：`app_id` + `Sign`（MD5 签名）；小程序端不持有密钥，需由后端代理或使用轻量签名中转。
  - 当前凭证（勿提交到版本库，建议仅用于本地调试或放入环境变量）  
    - `AppId = xxx`  
    - `AppSecret = xxx`
- 接口：`GET /parse`
  - 请求参数（query）：
    - `url` *string, 必选*：需要去水印的原始视频/图集链接。
    - `is_title` *int, 可选*：是否区分标题与文案，0/1，默认0，仅 platform=9 时有效。
    - `dm_id` *string, 可选*：套餐 ID；不传则使用最近到期套餐。
  - 响应（公共格式）：
```json
{
  "code": 0,
  "data": {
    "type": "类型",
    "video": [],
    "images": [],
    "audio": [],
    "cover": "",
    "text": "",
    "platform": 1,
    "author": {},
    "other": {},
    "id": "",
    "title": ""
  },
  "message": "ok"
}
```
- 结果字段含义  
  - `video/images/audio`: 去水印后的媒体资源列表（URL 数组）。
  - `cover`: 封面 URL；`text`：文案；`title`: 标题（需 is_title=1 且 platform=9）。  
  - `platform`/`author`/`other`/`id`：平台相关元数据（部分平台可用）。
- 失败码：参考供应商错误码表（需接入方补充映射为用户可读提示）。
- 时延与超时：建议前端 15–20s 超时，失败可重试一次。
- 示例（Java）供参考：
```java
ApiClient client = new ApiClient("appId","appSecret","https://gateway.diadi.cn/api");
Map<String,String> params = new HashMap<>();
params.put("url", "<video_or_gallery_link>");
Map<String,Object> resp = client.make(params); // GET /parse
```
- 签名规则（PHP 说明转前端/后端通用伪代码）  
  1) 将业务参数与系统参数合并：`params + {app_id}`  
  2) 对 key 升序排序（`ksort`）  
  3) URL 编码 value，拼接为 `key=urlencode(value)`，用 `&` 连接形成 `queryStr`  
  4) 末尾直接拼接 `AppSecret`：`signBase = queryStr . AppSecret`  
  5) `Sign = md5(signBase)`，加入请求 Header `Sign`  
  6) 最终请求示例：  
     `GET https://gateway.diadi.cn/api/parse?app_id=88030298&url=<编码后URL>`  
     Header: `Sign: <md5签名>`  
- 推荐接入方式  
  - **后端代理**：前端仅传 `url`/`is_title`/`dm_id` 给后端，后端代为签名并转发到网关，再将结果返回前端。避免暴露 `AppSecret`。  
  - **短期签名中转**：如需前端直连，可让后端生成一次性签名或短时 token，前端带上调用；需严格控制时效与来源。
- 前端适配要点  
  - 小程序不直接暴露 appSecret：推荐方案 A）由后端提供去水印转发接口，前端只传 `url`；方案 B）后端生成一次性签名/短期 token 给前端调用网关（需评估安全性与时效）。
  - 结果资源多为外链，需加入小程序 downloadFile/preview 合法域名。

## 8. 小程序端技术方案
1) API 封装  
   - 在 `utils/api.js` 增加 `watermarkApi.remove(filePath, options)`，内部用 `wx.uploadFile` 指向 `WATERMARK_API_BASE + /v1/watermark/remove`，并透传 headers/超时。
   - 配置项放入 `utils/config.js`：
     - `WATERMARK_ENABLE`（bool）
     - `WATERMARK_API_BASE`
     - `WATERMARK_API_KEY`
     - `WATERMARK_TIMEOUT_MS`
   - 开关控制：当配置缺失或关闭时，隐藏 UI 入口。

2) 处理流程  
   - 用户选文件后，点击「去水印」→ 调用 `watermarkApi.remove`。
   - 收到 `result_url` 后，用 `wx.downloadFile` 拉取到本地临时路径，存为 `processedFilePath`。
   - 预览对比：`wx.previewImage` 或自定义对比组件；默认选中去水印版本。

3) 订单提交改动  
   - `submitOrder` 里根据 `useProcessed` 选择上传文件路径。
   - 上传成功后保持现有跳转逻辑。

4) 域名与安全  
   - 将外部 API 域名加入微信小程序后台的「uploadFile 合法域名 / request 合法域名」。
   - 仅支持 HTTPS；校验证书。
   - 如 API 返回 URL 非同域，需要同样配置为 downloadFile 合法域名。

5) 体验与性能  
   - 处理等待时展示进度/旋转动画；>15s 提示可继续等待或使用原文件。
   - 文件大小上限遵循外部 API 与微信上传限制（示例：<=20MB 图片）。
   - 支持单文件；多文件批量不在本迭代。

## 9. 错误处理与降级
- 上传失败：提示“去水印失败，已切换回原文件”，自动关闭 `useProcessed`。
- 超时：可重试一次（指数退避），再失败则回退。
- 不支持的格式：前端校验扩展名，提前阻止（bmp/tiff等视 API 支持决定）。
- 下载处理结果失败：提示并允许重试；成功后再继续。

## 10. 开发拆解与代码触点
- 配置：`utils/config.js` 增加去水印相关字段与 getter。
- API 封装：`utils/api.js` 新增 `watermarkApi`。
- 预约页：`pages/booking/booking.js/wxml/wxss` 增加按钮、loading、预览与状态管理。
- 订单详情：`pages/order-detail/order-detail.*` 增加 tag、优先预览去水印文件。
- （可选）预览独立页：`pages/watermark-preview/*`（如需要对比 UI）。
- 文案/提示：保持与现有 Toast 风格一致。

## 11. 配置与环境要求
- 新增配置示例（本地开发）：
  - `WATERMARK_ENABLE: true`
  - `WATERMARK_API_BASE: 'https://api.example.com'`
  - `WATERMARK_API_KEY: '<local-dev-key>'`
  - `WATERMARK_TIMEOUT_MS: 20000`
- DevTools/真机需在「项目配置」里同步上传/下载合法域名。

## 12. 测试用例（最小集合）
- 成功路径：常见 JPG/PNG，处理成功，提交订单，后端收到去水印文件。
- 失败回退：API 返回错误码 → 自动切回原文件并可提交。
- 超时：>20s 超时提示，用户可取消或继续等待。
- 预览：对比模式显示正常；点击原图/去水印图切换。
- 域名配置缺失：入口隐藏。
- 大文件/不支持格式：前端校验阻止并提示。
- 订单详情：处理标识展示，预览打开去水印版本。

## 13. 验收标准（DoD）
- 配置开关可控，关闭后功能入口不出现。
- 去水印成功率≥95%（基于测试集）；失败均有清晰提示且可继续下单。
- 处理后的文件正确上传并在后端可访问。
- 日志：API 调用失败在控制台有定位信息，避免泄露密钥。

## 14. 依赖与风险
- 外部 API 稳定性与费用；需监控 QPS/限流策略。
- 域名备案与微信审核：新增域名需提前报备。
- 文件体积限制：若用户文件过大可能导致上传失败，需前端预检查。

## 15. 待确认事项
- 外部 API 最终域名、鉴权方式与配额。
- 是否需要在后端存储原始文件与去水印文件的双版本。
- 是否需要在订单详情中支持重新去水印/重新上传（本版暂不做）。

## 16. 实施建议里程碑
- D0：确认外部 API 契约与域名备案。
- D1：完成 `watermarkApi` 封装与配置开关；联调成功。
- D2：完成预约页 UI/交互；基本流程可跑通。
- D3：完善错误回退、预览、标记；补充测试用例。
- D4：预发布、灰度验证；准备审核材料（新增域名说明）。
