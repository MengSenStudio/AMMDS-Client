# AMMDS Client

AMMDS 服务的终端客户端。定位为 **内容预览与使用端**：只负责服务发现、登录认证、
数据获取、内容展示与用户交互，不承担任何服务端管理能力。

规划与架构约束见仓库根目录的 [`../AMMDS-Client.md`](../AMMDS-Client.md)。

---

## 1. 当前状态

| 能力 | 状态 |
| --- | --- |
| Flutter 跨平台工程（Android / iOS / Windows / macOS / Linux） | ✅ |
| Theme / Dark Mode / 设计令牌 | ✅ |
| 国际化（中文 / English） | ✅ |
| 网络层（超时策略、重试、错误归一化、日志脱敏） | ✅ |
| 本地存储（普通配置 / 敏感配置 / 安全存储抽象） | ✅ |
| **服务发现（服务端周期广播 + 客户端主动探测，双模式）** | ✅ |
| **服务端侧发现服务（`src/` 后端真实实现，含周期广播）** | ✅ |
| 服务端选择 / 手动配置 / 连接测试 | ✅ |
| **接口方言自动探测（Client API / 既有公开接口）** | ✅ |
| **服务端侧 Client API（`/api/client/v1/**` 全量实现）** | ✅ |
| 登录认证（客户端提交 `RSA(明文)`，服务端比对） | ✅ |
| Token 管理（请求驱动刷新、单飞并发、失效清理；访问令牌 + 独立刷新令牌） | ✅ |
| Session 管理（启动恢复、实际校验、生命周期） | ✅ |
| Bootstrap 启动流程 / 路由守卫 | ✅ |
| 开屏页：官方（品牌缩放动画 / 静态页，无跳过）与广告（含跳过）两种形态 | ✅ |
| 登录页：右上角设置、记住密码、忘记密码底部面板、发现内网服务器入口 | ✅ |
| 主界面（移动端底部导航 / PC 左侧导航 / 响应式） | ✅ |
| 影视 / 人物 / 小说 / 漫画 列表 + 详情（含扩展属性 / 图集 / 人物关联作品） | ✅ |
| **小说阅读器（翻页 / 滚动双模式、目录、版心 / 页边距 / 首行缩进、四套配色、沉浸式全屏）** | ✅ |
| **漫画阅读器（服务端章节图片、翻页 / 连续滚动、缩放、沉浸式全屏）** | ✅ |
| **阅读进度：本地离线可用 + 服务端跨设备同步（后写者胜）** | ✅ |
| **封面与章节图片资源接入（相对路径归一化为公开图片接口）** | ✅ |
| **官方推送通告（`promote.json`）：登录后 / 启动时展示窗口内通告，可「已读」或跳转** | ✅ |
| **影视播放：可播放资源清单 + 播放源切换 + 能力协商（直接播放 / 不支持时给出原因）** | ✅ |
| **桌面外壳（Windows / macOS / Linux）：托盘图标、关闭最小化到托盘、开机自启** | ✅ |
| **管理模块（个人信息 / 服务器 / 应用配置 / 关于），从页面右上角头像进入** | ✅ |
| **多设备尺寸布局适配（360dp ~ 1920dp）** | ✅ |
| **Web（PWA）目标平台** | ✅ 已编译验证（`flutter build web`），并在浏览器完成端到端走查（见 6.11） |
| 离线下载 / 收藏 | ⏳ 后续版本 |

---

## 2. 环境要求

* Flutter `3.47.x`（stable），Dart `3.13+`
* 目标平台工具链（Windows 桌面需 Visual Studio，Android 需 Android SDK）

```bash
flutter --version
flutter doctor
```

---

## 3. 快速开始

```bash
cd client
flutter pub get
flutter gen-l10n          # 生成多语言代码
flutter run -d windows    # 或 android / ios / macos / linux / chrome
```

### 常用命令

```bash
flutter analyze                            # 静态分析（应为 No issues found）
flutter test                               # 单元测试 + Widget 测试
flutter test integration_test -d windows   # 端到端测试（需桌面设备）
dart format .                              # 代码格式化
```

### 生成安装包

```powershell
pwsh -File scripts/build_installer.ps1                        # Android（全部架构）+ Windows
pwsh -File scripts/build_installer.ps1 -Targets android       # 只出 Android
pwsh -File scripts/build_installer.ps1 -Clean                 # 先 flutter clean
pwsh -File scripts/build_installer.ps1 -Proxy http://127.0.0.1:7897  # 受限网络
```

产物集中输出到 `client/dist/`（已在 `.gitignore` 中忽略）：

| 平台 | 产物 | 说明 |
| --- | --- | --- |
| Android | `AMMDS-release.apk` | **通用包**：一次适配所有架构 |
| Android | `AMMDS-arm64-v8a-release.apk` | 64 位 ARM 分包（体积最小，真机首选） |
| Android | `AMMDS-armeabi-v7a-release.apk` | 32 位 ARM 分包（老设备） |
| Android | `AMMDS-x86_64-release.apk` | x86_64 分包（模拟器） |
| Android | `AMMDS-Android-<版本>.apk` | 与通用包内容一致，按版本命名（TODO 约定名） |
| Windows | `AMMDS-Windows-<版本>.zip` | 绿色安装包：exe 与 Flutter / 插件运行库共多个文件，整体打包分发 |

脚本特性（保证开发人员可直接执行）：

* **前置检查**：缺 Flutter / 缺 Android SDK 时直接报错并给出可执行的处理建议；
* **产物校验**：通用包与三个架构分包逐个校验存在后再复制，缺件直接失败，
  不会出现「脚本成功但产物不全」；
* **受限网络**：Maven Central 会把部分构件（如 `kotlin-compiler-embeddable`）
  301 重定向到 GitHub releases，github.com 不可达时构建失败——用 `-Proxy`
  指定本地代理即可（等价于给 Gradle 注入 `-Dhttps.proxyHost/-Dhttps.proxyPort`）。

环境要求：Flutter SDK；Android 需要 SDK（`platform-tools`、`platforms;android-36`、
`build-tools;36.0.0`、`ndk;28.2.13676358`）与 JDK 17~21（AGP 要求）；
Windows 需要 Visual Studio 的「使用 C++ 的桌面开发」工作负载。首次 Android 构建
会自动安装 CMake。

---

## 4. 目录结构

```text
client/
├── lib/
│   ├── app/                 # 应用装配层
│   │   ├── app.dart               # 根组件（Theme / l10n / Router）
│   │   ├── app_container.dart     # 全局依赖容器（Riverpod Providers）
│   │   ├── app_router.dart        # 路由与守卫
│   │   └── route_paths.dart
│   ├── core/                # 基础设施层
│   │   ├── constants/             # 运行环境、API 路径、超时、发现协议常量
│   │   ├── discovery/             # 局域网发现协议（编解码 / 传输 / 服务）
│   │   ├── errors/                # 统一错误模型
│   │   ├── l10n/                  # i18n（arb + 生成代码）
│   │   ├── logging/               # 分级日志 + 敏感信息脱敏
│   │   ├── network/               # Dio 封装、拦截器、错误映射
│   │   ├── platform/              # 平台相关（数据目录）
│   │   ├── storage/               # 配置 / 安全存储抽象与实现
│   │   ├── theme/                 # 设计令牌、主题与阅读器配色
│   │   └── utils/                 # RSA、防抖、图片地址归一化、正文解析
│   ├── data/                # 数据层
│   │   ├── api/                   # Client API 访问（含方言实现）
│   │   ├── dto/                   # 接口 DTO 与解析
│   │   └── repositories/          # 仓库实现（内容 / 阅读设置与进度 / 设置）
│   ├── domain/              # 领域层
│   │   ├── entities/              # 领域模型（内容 / 阅读 / 认证 / 服务端）
│   │   ├── repositories/          # 仓库接口
│   │   └── services/              # Session / Server / Bootstrap 管理器
│   ├── features/            # 业务模块（每个模块自包含）
│   │   ├── auth/  splash/  home/  media/  people/  novel/  comic/  settings/
│   │   └── （novel/comic 内含 detail + reader 页面）
│   └── shared/              # 跨模块复用（Widget / Layout / State）
├── docs/                    # 架构、主题、国际化、发现协议、API、测试报告
├── test/                    # 单元测试与 Widget 测试
├── test_support/            # 测试公共设施（模拟服务端、假传输、装配）
├── integration_test/        # 端到端测试（测试桩 + 真实后端）
├── scripts/                 # 端到端测试数据准备脚本、安装包生成脚本
├── third_party/             # 依赖兼容补丁副本（见 6.5）
└── assets/                  # 图片 / 图标 / 动画 / 字体
```

> `scripts/build_installer.ps1` 一键产出安装包：Android 为 `AMMDS-Android-<版本>.apk`，
> Windows 为绿色安装包压缩包 `AMMDS-Windows-<版本>.zip`，产物集中输出到 `client/dist/`
> （见 3「生成安装包」）。

---

## 5. 架构分层

```text
Presentation   (lib/features/**, lib/shared/**)
      │  只依赖 Application / Domain 接口
      ▼
Application    (lib/domain/services/**, lib/app/app_container.dart)
      │  编排业务流程与状态
      ▼
Domain         (lib/domain/entities/**, lib/domain/repositories/**)
      │  纯模型 + 接口，不依赖 Flutter / Dio
      ▼
Data           (lib/data/**)
      │  仓库实现、DTO、Client API
      ▼
Infrastructure (lib/core/**)
         网络、UDP、存储、日志、主题、i18n
```

依赖方向严格单向：`UI → Controller/Service → Repository → API → HTTP`。
UI 不直接调用 Dio，也不直接解析 HTTP 状态码。

更多说明见 [`docs/architecture/README.md`](docs/architecture/README.md)。

---

## 6. 关键设计说明

### 6.1 服务发现（唯一需要服务端配合的协议）

客户端通过 UDP 发现局域网内的 AMMDS 服务端，**服务端实现已落地在 `src/` 后端**。
同时支持两种模式，二者共用同一套协议字段与 `server_id` 去重键：

| 模式 | 解决的问题 | 端口 |
| --- | --- | --- |
| 客户端主动探测 → 服务端应答 | 服务端刚启动，还没到下一次广播时间点 | 探测发往 `47823` |
| 服务端周期广播 → 客户端被动接收 | App 打开时服务端已在线 | 广播发往/客户端绑定 `47824` |

* 两个端口**刻意分离**：客户端需要长期绑定端口才能被动接收广播，与探测端口相同
  会导致同机部署时抢占端口；绑定失败会自动回退为临时端口（仍可靠探测发现）
* 登录页 / 服务端选择页使用 `DiscoveryWatcher` **持续发现**（每 5s 主动探测一次 +
  随时接收广播），而不是「打开页面扫描一次」
* 服务端默认每 15s 广播一次（`ammds.discovery.announce-interval-seconds`）
* 非法响应、协议不兼容响应会被忽略并计数，不影响其他服务端
* 响应缺少 `host` 时回退为报文来源地址

服务端侧：`DiscoveryServer`（UDP 收发 + 周期广播调度）+ `DiscoveryProtocol`（编解码）+
`DiscoveryProperties`（`ammds.discovery.*` 配置）。

协议细节与后端验证步骤见 [`docs/discovery/README.md`](docs/discovery/README.md)。

### 6.2 两套接口方言

服务端可能只实现文档约定的 Client API，也可能只提供既有的公开接口
（`/api/oauth/**`、`/api/pub/**`）。客户端在**连接测试阶段探测一次**并把结果
写入服务端档案，之后固定使用同一路径：

```text
probe()
  ├── GET /api/client/v1/health   成功 → clientV1
  └── GET /api/oauth/secret       成功 → ammdsPublic
```

两种方言的密码约定不同，均由实现内部处理，上层无感知：

| 方言 | 密码约定 |
| --- | --- |
| `clientV1` | `RSA(明文)` |
| `ammdsPublic` | `RSA(MD5^5(明文))`（与既有服务端 `UserEntity` 一致） |

细节见 [`docs/api/README.md`](docs/api/README.md) 第 0 节。

### 6.3 令牌刷新

* **请求驱动**：不采用固定 `Timer.periodic`，而是在发起业务请求前判断
  访问令牌是否进入刷新窗口（默认剩余 60 秒）。
  **注意：刷新只在这一个入口发生**（`SessionManager.currentAccessToken()`），
  拦截器不再额外无条件刷新一次——否则每个业务请求都会重新签发令牌，
  服务端每次签发都会记一条日志，主界面并发加载四个列表就会瞬间刷屏
* **并发单飞**：同一时间只允许一个刷新请求，并发调用共享同一个 `Future`
* **失败处理**：刷新失败 → 清理认证信息 → 状态置为 `expired` → 回到登录页
* **两个令牌**：登录下发访问令牌（2 小时）与刷新令牌（30 天，带 `kind=refresh`
  用途声明）。刷新令牌有效期远长于访问令牌，因此访问令牌过期后仍可免密续签；
  服务端保持无状态（不维护刷新令牌存储，不做吊销）
* **公开方言**：`/api/pub/**` 没有续签接口，这些请求显式声明
  `requiresAuth: false`（既不需要令牌，也不会因为「刷新接口不存在」被误判为会话失效）

### 6.4 开屏页（品牌区 4/5 + 名称与版权 1/5）

布局固定为 4:1 两段，`type` 由服务端 `GET /api/client/v1/splash` 决定，
接口不可达 / 404 / 超时（1.5s 上限）时回落到**本地官方开屏**，因此开屏永远可展示：

```text
┌──────────────────────────┐
│                          │
│        品牌区 4/5        │  官方：透明品牌图标（或静态页）
│                          │  广告：广告图 + 右上角「跳过」
├──────────────────────────┤
│      产品名称（主标题）    │  1/5
│      版权等小灰字         │
└──────────────────────────┘
```

| 类型 | 品牌区 | 跳过按钮 |
| --- | --- | --- |
| `official`（默认） | 透明品牌图标缩放动画（`zoom`）或静态页（`static`） | **无** |
| `ad` | 广告图（加载失败自动回落官方开屏） | 有（可配置延迟倒计时） |

品牌动画只用**缩放**（不用旋转）：位图绕 Y 轴转动时投影宽度会收缩，
观感是「图标忽大忽小、动线很乱」。现在是一条与开屏时长等长的时间线——
入场淡入并放大（0.86 → 1.0）→ 缓慢放大到 1.08 → 回落到常态 1.0，
**动画收束的瞬间开屏关闭**，因此不会出现「动画没播完就跳走」的割裂感。

离开开屏的时机由 `SplashPage` 统一决定（路由不再自行跳转）：
官方开屏保证至少展示 `AppMotion.splash`（3.6s，与缩放时间线一致），
广告开屏展示满 `duration_ms`，另有 12s 兜底超时。

> 客户端**不再随包分发 3D 模型**（原先的 `assets/models/logo.glb` 已移除）：
> 解析 Draco 压缩的 glTF 需要额外渲染能力，纯粹为了开屏动画付出体积与加载成本并不划算，
> 现使用透明背景的品牌位图 + 缩放动画实现等价的品牌感（见 `AppLogo3D`）。

### 6.5 登录页

对齐 `docs/设计参考/登录参考页面.png`，并按窗口宽度切换两种承载：

```text
窄屏（< 1024dp）                        宽屏（≥ 1024dp）
  ⚙ 设置（右上角）                        左侧品牌区            右侧登录卡片
  ┌─────────────────────┐              ┌──────────────┐   ┌──────────────┐
  │ 品牌图标 + 应用名称   │              │              │   │ 服务端地址     │
  │ 服务端地址 / 账户 / 密码│              │ 登录品牌图     │   │ 账户 / 密码    │
  │ 记住密码   忘记密码？  │              │ + 应用名称     │   │ 记住密码 忘记密码│
  │ [      登录      ]   │              │ + 一句话说明   │   │ [    登录     ] │
  │ 发现内网服务器 →      │              └──────────────┘   └──────────────┘
  └─────────────────────┘
```

* **背景**不再使用纯色：品牌色与页面背景插值渐变 + 两处径向柔光（不使用模糊滤镜，
  避免每帧额外开销）；表单承载在一张带描边与阴影的卡片上
* **品牌图按用途区分**（见 `AppAssets`）：登录页 / 开屏用**无文字、无背景**的透明图标
  （宽屏左栏与窄屏卡片顶部都是它，且整体居中），应用图标（自带白底方块）
  只用于平台图标与头像；品牌名与说明以文本单独排版，避免与图片里自带的名称重复
* 「**忘记密码**」通过 `MainAxisAlignment.spaceBetween` 精确贴在表单右边缘，
  与输入框右边界对齐；点击后打开**底部面板**（与右上角设置同一种承载方式），
  而不是弹出的对话框
* 底部的发现状态只统计**本次真实发现到的服务端**（历史档案不算），
  因此不会再出现「一个都没搜到却显示『发现 2 个服务端』」的矛盾；
  平台不支持 UDP 发现时（Web）直接说明原因并禁用「重新搜索」
* **右上角设置**面板分两组且刻意拉开间隔，避免混淆：
  ① 外观与应用（主题 / 语言 / 日志级别）；② 数据与隐私（清除缓存 / 版权与隐私）
* **服务端地址**是表单第一个字段：发现到服务端或从服务端选择页返回时自动预填
  （由「当前服务端」变更事件驱动），用户已输入的内容不会被覆盖
* **记住密码**：用户名与密码只写入系统安全存储（Keystore / Keychain / 加密文件），
  普通配置里只保存一个布尔开关；关闭开关会立即删除凭据
* **忘记密码**仅作提示：客户端无法重置服务端账号，指引前往服务端用恢复密钥或联系管理员
* 底部「发现内网服务器」进入独立的选择页；服务端列表不再内嵌在登录页
* 登录错误优先展示服务端返回的业务文案（如「账户或密码错误」「账号已被禁用」），
  而不是统一吞成「服务端异常」

### 6.5.1 发现内网服务器（服务端选择页）

页面分两个区域，避免「搜到的」与「连过的」混在一起：

```text
┌────────────────────────────────┐
│ 状态文案（搜索中 / 发现 N 个）  [重新搜索] │
├────────────────────────────────┤
│ 搜索结果                        │  本次网络中发现的服务端（按 server_id 去重）
│  ├ AMMDS Test Server           │
│ 历史服务端                      │  仅包含**连接成功过**的服务端（按最近连接倒序）
│  ├ 家里的小主机                  │
└────────────────────────────────┘
```

* 「重新搜索」会**立即补发一次主动探测**，并给加载态设置 900ms 的可见下限：
  UDP 探测几乎瞬时返回，没有下限用户根本看不到反馈，会误以为按钮没反应；
  若监听已被意外停止（如上一次搜索抛错），点击会先把监听重新拉起
* **按 `server_id` 去重**，同一服务端不会重复展示；结果区会排除已在历史区出现的条目
* 会跳过热点 / ICS 网关这类「伪服务端」（`ServerManager.ignoredHosts`，默认 `192.168.137.1`）：
  它响应 UDP 探测但不提供 AMMDS 服务；`127.0.0.1` / `localhost` 属于受支持地址，不会跳过
* 「历史服务端」的判定依据是 `ServerProfile.lastConnectedAt`（登录 / 连接成功时写入），
  仅被发现但从未连接过的档案不会进入历史区
* 移除服务器后列表立即刷新；该服务端若仍在网内，可通过「重新搜索」重新出现在结果区

### 6.5.2 阅读器（小说 / 漫画）

两个阅读器共用 `ReaderImmersive` 混入的沉浸式行为，对齐主流阅读器操作逻辑：

* 进入后操作栏（导航栏 + 底栏）展示 **4s 后自动隐藏**，并切换为沉浸式全屏
  （隐藏系统状态栏 / 导航栏）；点击正文区域随时切换，翻页会重置隐藏计时
* 离开阅读器时恢复系统 UI，不会把沉浸态泄漏到其它页面
* **小说**：**翻页 / 滚动双模式**（默认翻页，与服务端网页阅读器一致）。翻页模式支持
  点击左 / 中 / 右分区、横向滑动、方向键 / 空格 / PageUp·PageDown、鼠标滚轮翻页，
  章末可自动进入下一章；排版设置含字号 ±2（12~34）、行距 ±0.2、版心宽度、页边距、
  首行缩进、翻页动画，另有章节目录、上一章 / 下一章与常显进度线
* **漫画**：翻页（左 / 中 / 右三区点击：上一页 / 显隐操作栏 / 下一页）、双指缩放 1~4 倍、
  连续滚动（纵向长图，**同样支持点击画面切换操作栏**，否则操作栏自动隐藏后没有任何
  可点击区域，无法再唤出返回 / 目录 / 设置）、章节目录、上一话 / 下一话，配色同上
* 阅读设置持久化在本地；阅读进度本地 + 服务端双写，详见 6.5.3

### 6.5.3 阅读进度同步（跨设备续读）

进度采用「**本地优先 + 服务端对齐**」，两端职责清晰：

```text
读取 readProgress(kind, id)
  ├─ 本地有记录？ ──否──> 采用服务端记录并回写本地（新设备首次打开）
  ├─ 服务端更旧 / 时间未知 ─> 保留本地
  └─ 服务端更新 ────────> 采用服务端并回写本地

写入 writeProgress(progress)
  ├─ 本地立即落盘（离线也生效）
  └─ 服务端同步「尽力而为」：不阻塞调用方（滚动会高频写入），失败只记日志
```

* 合并判定用**服务端下发的 `updated_at`（Unix 毫秒）**做后写者胜；
  服务端未下发时间时不覆盖本地，避免用未知时间的远端记录毁掉本地位置
* 未登录 / 未配置服务端时通道为空，退化为纯本地进度，阅读体验不受影响
* 两套方言都已接入：

| 方言 | 读取 | 保存 |
| --- | --- | --- |
| `clientV1` | `GET /api/client/v1/novels/{id}/progress`、`GET /api/client/v1/comics/{id}/progress` | `POST` 同路径 |
| `ammdsPublic` | `GET /api/pub/novel/progress?novelBookId=`、`GET /api/pub/comic/progress?comicAlbumId=` | `POST /api/pub/novel/progress/save`、`POST /api/pub/comic/progress/save` |

* 位置字段的语义在两侧都保持单一：小说用 `percent`（0~1，客户端模型为 0~100 百分数），
  漫画用 `page_no`（从 1 开始）；换算集中在 `ReadingProgressDto`，不散落到阅读器
* 与书城侧（`src/` 的 `NovelWebController` / `ComicWebController`）**共用同一份进度数据**，
  因此在书城读过的位置，客户端打开阅读器即可续读，反之亦然

### 6.6 管理模块

**不再占用底部导航项**：底部只保留四个内容入口（影视 / 人物 / 小说 / 漫画），
管理页由每个内容页**右上角的账号头像**（`AccountAvatarButton`）进入，
PC 端左侧导航栏底部同样提供该入口。管理页包含：

| 分组 | 内容 |
| --- | --- |
| 个人信息 | 头像、昵称、用户名、角色、邮箱、手机号、注册/最近登录时间、账号状态、退出登录 |
| 服务器 | 当前服务端、名称、版本、API 版本、接口方言、HTTPS、能力标签、连接测试、切换/重新发现 |
| 应用配置 | 主题（跟随系统/浅色/深色）、语言（跟随系统/中文/English）、日志级别 |
| 关于 | 客户端版本、客户端标识、发现协议、开源协议、项目信息 |

### 6.7 多设备布局适配

响应式断点为 `compact < 600`、`medium < 1024`、`expanded ≥ 1024`：

| 尺寸 | 导航形态 | 内容布局 |
| --- | --- | --- |
| compact（360/430 dp） | 底部 `TDBottomTabBar` | 单列网格，管理页分组卡片纵向排列，卡片头部按钮换行 |
| medium（834 dp） | 左侧 `NavigationRail` | 自适应网格 |
| expanded（1440/1920 dp） | 左侧 `NavigationRail` | 自适应网格 + 宽松内边距 |

布局适配由 `test/app_widget_test.dart` 的「设备尺寸适配」用例覆盖，
在 360×640 / 430×932 / 834×1112 / 1440×900 / 1920×1080 五种视口下断言
无溢出且导航形态正确。

### 6.8 路由与转场

路由集中定义在 `app_router.dart`，并按「页面层级」而不是「平台默认」选择转场：

| 页面 | 转场 | 原因 |
| --- | --- | --- |
| 开屏 / 登录 / 四个顶级 Tab | **无转场**（`NoTransitionPage`） | Tab 之间没有层级关系，Material 默认的「中心放大」动画既突兀，也会让底部导航栏看起来消失后重建 |
| 详情 / 管理 / 服务端发现 | 右侧滑入 + 淡入（`CustomTransitionPage`） | 符合层级导航的通用预期 |
| 阅读器 | 淡入淡出 | 阅读器会进入沉浸式全屏，且漫画阅读器的横向滑动手势另有含义 |

导航栈安全：所有「子页面」入口一律使用 `context.push`（而**不是** `context.go`），
所有返回按钮统一走 `popOrGo(context, fallback)`。因为 `go` 会**替换**当前路由而不是
压栈，深链直接进入页面时栈里没有上一页，`context.pop()` 会抛出
`GoError: There is nothing to pop`——这正是「部分操作后无法返回」的根因。

顶部导航栏的返回按钮**必须**用 `TDNavBar(useDefaultBack: false)` +
`appBackBarItems(context, fallback)`（见 `app/navigation.dart`）：TDesign 的默认返回按钮
在触发 `onBack` 之后还会再执行一次 `Navigator.maybePop`，若 `onBack` 内部已经返回
（`popOrGo`），一次点击就会退两层——阅读器因此会跳过详情页直接回到列表。

### 6.9 依赖容器与环形依赖

`app_container.dart` 是唯一依赖入口。注意网络层与 `SessionManager` 之间
刻意使用**延迟解析**（`resolveAuthRepository`、回调内 `ref.read`），
否则会形成 `SessionManager → AuthRepository → HttpClient → SessionManager`
的环形依赖，Riverpod 会直接抛出 `CircularDependencyError`。

### 6.10 third_party 兼容补丁

`tdesign_flutter` 0.2.x 通过 `class _TDIconsData extends IconData` 实现图标常量，
而 Flutter 3.35 / Dart 3.13 起 `IconData` 成为 `final class`，禁止包外继承，
导致该版本无法编译。

因此仓库内 `third_party/tdesign_flutter/` 是官方 0.2.8-fix.1 的**兼容补丁副本**，
仅把图标常量改为直接使用 `IconData` 的命名参数构造（字形与语义完全一致），
并通过 `dependency_overrides` 指向它。上游提供支持 Dart 3.13+ 的版本后，
可以删除该目录与 `dependency_overrides` 中的对应条目。

补丁位置：`third_party/tdesign_flutter/lib/src/components/icon/td_icons.dart`
（文件头部有说明注释）。

### 6.11 目标平台与 Web 客户端

工程已生成 Web 目标（`client/web/`：`index.html`、`manifest.json`、PWA 图标，
`.metadata` 中已登记 `platform: web`）。为了让 Web 端也能编译，
基础设施里所有 `dart:io` 依赖都已**收敛到条件导入**：

| 原位置 | 拆分方式 |
| --- | --- |
| `core/errors/app_exception.dart` | 错误码 / 文案提取抽到 `socket_failure.dart`（`socket_failure_io.dart` / `socket_failure_web.dart` 条件导出），归类逻辑本身与平台无关 |
| `core/storage/storage_impl.dart` | 拆为 `storage_impl_file.dart`（IO）、`storage_impl_memory.dart`（通用）与 `storage_factory_io/web.dart`；装配层调用 `createPreferencesStorage()` / `createSecureStorage()` |
| `core/discovery/discovery_transport.dart` | 只保留抽象与 `FakeDiscoveryTransport`；真实 UDP 实现移到 `discovery_transport_udp.dart`，Web 端由 `discovery_transport_web.dart` 提供同名空实现 |
| `core/platform/app_paths.dart` | 保持 IO 专用，仅被 `storage_impl_file.dart` 引用（Web 分支不会被编译进去） |

```bash
flutter run -d web-server --web-port=8080   # 浏览器访问 http://127.0.0.1:8080
flutter run -d chrome                       # 直接在 Chrome 内调试
flutter build web --release                 # 产出 build/web
```

已在 Chrome 上完成端到端走查（开屏 → 登录 → 四类列表 / 详情 → 小说与漫画阅读器 →
管理入口 → 返回导航 → 列表分页 / 加载更多 / 刷新 / 搜索），结论见
[`docs/testing/e2e-report.md`](docs/testing/e2e-report.md) 第 11 节。

Web 端的已知差异（浏览器能力决定，无法绕过）：

* **服务发现不可用**：浏览器沙箱不支持 UDP 收发，`discovery_transport_web.dart`
  的 `open()` 会成功但永远收不到报文，因此「发现内网服务器」列表为空；
  请改用登录页手填服务端地址（`http://host:port`）。相应地，依赖 UDP 的
  `live_backend_test.dart` / `live_public_backend_test.dart` 不能在 Web 上执行；
* **子路由不写入地址栏**：详情页 / 阅读器由 `context.push` 压栈，浏览器地址栏仍停留在
  Tab 根路径（`#/main/novel`），因此 Web 端暂不支持「复制链接直达详情 / 刷新后停留在原页面」；
  页面内的返回按钮不受影响（走 `popOrGo`）；
* **本地持久化降级为内存**：不引入 `localStorage` 相关依赖，
  刷新页面后需要重新登录、重新选择服务端；
* 原生安全存储、窗口尺寸响应式、系统 UI 沉浸式全屏仍需在对应真机 / 桌面验证。

### 6.12 分平台测试矩阵（哪些用例只能在客户端跑）

`test/` 与 `integration_test/` 的用例对运行平台有不同要求，按下面的矩阵选择命令：

| 用例 | Windows / macOS / Linux | Android / iOS 真机 | Chrome（Web） | 说明 |
| --- | --- | --- | --- | --- |
| `test/**`（单元 + Widget） | ✅ | — | ❌ | `flutter test` 在 Dart VM 上执行，不经浏览器 |
| `integration_test/e2e_test.dart`（服务端测试桩） | ✅ 首选 | ✅ | ❌ | 需要**真实 UDP socket** 做发现，Web 跑不了发现链路 |
| `integration_test/live_backend_test.dart` | ✅ | ✅ | ❌ | 需要 UDP 发现 + 真实服务端 |
| `integration_test/live_public_backend_test.dart` | ✅ | ✅ | ❌ | 需要真实服务端 |
| `integration_test/live_ui_test.dart`（真实 App UI） | ✅ 首选 | ✅ | ❌ | 依赖桌面窗口尺寸 / 原生安全存储 |
| 浏览器走查（`flutter run -d web` + 手工/自动化浏览器操作） | — | — | ✅ 已执行 | 覆盖不依赖 UDP 与原生能力的全部界面链路，见 6.11 与测试报告第 11 节 |

> 「只能在客户端测试」的部分（**UDP 内网发现、原生安全存储、窗口尺寸响应式布局、
> 系统 UI 沉浸式全屏**）在浏览器里没有等价能力，必须按上表在桌面端或真机执行；
> 目标测试文档见 [`docs/testing/e2e-report.md`](docs/testing/e2e-report.md)，
> 其中的命令与断言即为这几类用例的验收依据。

### 6.13 图片与封面规范

封面、海报、图集、头像统一走 `AppImage`（唯一图片入口），规则：

| 项 | 约定 |
| --- | --- |
| 容器 | **固定尺寸**：显式 `width` / `height`，或由父级固定（如网格 `Expanded`） |
| 显示 | 默认 `BoxFit.contain`（**完整显示**，不裁切）；容器底色为次级表面色，留白呈现为「画框」 |
| 占位 | 地址为空 / 加载失败 → 统一的失败占位（不出现空白或破图） |
| 骨架 | 加载中 → 统一骨架底色 + 轻量指示 |
| 圆角 | 统一由 `AppRadius` 决定 |

内容卡片（`ContentCard`）额外把「标题区」固定高度、封面用剩余空间填充，
因此网格在不同窗口宽度下都不会纵向溢出。

### 6.14 组件库使用约定

界面优先使用 `tdesign_flutter`，避免自行拼装造成设计语言不统一：

| 场景 | 使用 |
| --- | --- |
| 页面标题栏 | `TDNavBar` |
| 按钮 / 输入框 / 搜索 | `TDButton` / `TDInput` / `TDSearchBar` |
| 底部导航（移动端） | `TDBottomTabBar`（4 个内容入口） |
| 列表单元格 | `TDCell` / `TDCellGroup` |
| 状态视图 | `TDLoading` / `TDEmpty`（统一封装在 `AppStateView`） |
| 轻提示 / 弹窗 | `TDToast`（`AppToast`）、`TDAlertDialog` / `TDConfirmDialog`（`AppDialog`） |
| 主题 | `TDTheme`（见 `AppTheme.tdesignData`） |

自研组件只保留 TDesign 没有对应能力的部分，并且都收敛在 `shared/widgets/`：
内容网格 `ContentGrid` / `ContentCard`（封面墙布局）、`AppImage`（图片加载与占位）、
`ReaderImmersive`（阅读器沉浸式行为）、阅读器配色选择色块（需要真实底色预览）。
**平台已提供的标准控件**（如 Material 的 `Checkbox` / `NavigationRail` / `RefreshIndicator`）
直接复用，不为了「统一」再包一层。

### 6.15 列表分页与刷新

四个内容列表共用 `ContentListController`（`features/media/presentation/pages/content_list_page.dart`）：

| 能力 | 实现 |
| --- | --- |
| 首屏 | 每页 20 条（`cursor` 作为页码传给服务端） |
| 加载更多 | 滚动到距底部 320px 时自动请求下一页，追加到列表尾部 |
| 刷新 | `refresh()` 把页码重置为 1 后重新加载 |
| 搜索 | 防抖后按关键词重新加载；清空关键词恢复全量 |

刷新有**两个入口**，原因是下拉刷新依赖触摸拖拽手势，而 Flutter 默认的
`ScrollBehavior.dragDevices` 不含鼠标——桌面端与 Web 端用户用鼠标根本拖不出
overscroll，也就永远触发不了 `RefreshIndicator`。因此在列表页标题行
（标题右侧、账号头像左侧）额外提供了一个显式的「刷新」图标按钮，
两个入口走同一个 `refresh()`。

详情页的章节列表同理：按 20 条一页渲染并提供「加载更多章节」，
避免上千章（真实数据存在 1677 章的小说）一次性构建造成卡顿。

### 6.16 官方推送通告（promote）

与网页端 `app/src/utils/promote.ts` **同源同语义**（对应 `app/src/components/navbar/index.vue`
的「官方推送」弹窗）：

```text
进入主界面（= 已登录）
  → GET https://file.lifebus.top/ammds/notice/promote.json
       ├─ 本地缓存未过期（10 分钟）→ 直接复用
       ├─ 远端拉取成功 → 校验（仅要求 id 非空）→ 写缓存
       └─ 远端失败 → 回落本地缓存（过期也用）
  → 筛出「当前时间落在 [pushTime, endTime] 内」且「当日未读」的通告
  → 逐条弹窗（banner + 标题 + 正文 + 提示）
       ├─「已读」  → 记为当日已读 → 展示下一条
       └─「前往」  → 打开官网链接 → 记为当日已读 → 展示下一条
```

* **数据源不是服务端**：官方推送由项目方以静态 JSON 托管（网页端也是直接拉这个地址），
  因此不经过 AMMDS 服务端，也没有 `/api/client/v1/**` 的相应接口；
  `PromoteRepositoryImpl` 刻意使用**独立 Dio 实例**（不挂 AMMDS 鉴权拦截器），
  避免把访问令牌发往第三方域名
* **「已读」是当日已读**：本地以 `yyyy-MM-dd` 记录，当天不再展示，次日若仍在推送窗口内
  会再次提醒——与网页端完全一致
* 触发点是**主界面首次挂载**：登录成功与「启动时本地会话仍有效」都会进入主界面，
  因此一个入口覆盖两种情况；同一进程只检查一次（切 Tab 不会重复请求）
* 通告属于提醒类信息：网络异常、JSON 结构异常都降级为空列表，不打断登录或启动流程
* **配图必须保持原始宽高比**：官方活动图既有 876×876 的正方形（微信赞赏二维码），
  也有电影海报等横图。因此配图只给「最大高度 260」这一个约束，用
  `BoxFit.contain` 居中绘制（`_PromoteBanner`），**不写死高度、不用 `cover`**——
  写死高度再 `cover` 会把任意比例的图裁成同一条横带，正方形二维码会被裁得认不出来。
  加载失败时展示「配图无法加载」占位，不影响正文与按钮

> 注意与服务端**系统通知**（`/api/admin/system/notice`，后台消息中心）的区别：
> 后者是站内消息/红点，属于管理端功能，与客户端这个「官方推送」是两套东西。

### 6.17 影视播放（可播放资源与能力协商）

一部影视可能对应**多个视频文件**（分集 / 分段，或同一影片散落在多个目录），
文件被移动或删除属于常态，因此：

```text
详情页「播放资源」
  ├─ 列出全部文件（含不可用项，标注「不可用」且不可点击）
  └─ 点击可用文件
        → POST /api/client/v1/media/files/{fileId}/playback（上报本机解码能力）
             ├─ direct / remux → 打开视频流（支持 Range 拖动），可随时「切换播放源」
             └─ unsupported    → 展示服务端给出的原因，不假装能播
```

* **能力探测**由 `PlaybackCapability.detect()` 按平台给出静态能力表
  （容器 / 视频编码 / 音频编码 / 最大码率 / 是否支持 HLS）：Flutter 没有统一的
  「查询系统解码器」接口，静态表更可靠，且宁保守勿冒进
* **播放地址**是「服务端根地址 + 决策返回的相对路径 + 访问令牌」：
  `<video>` 无法自定义请求头，所以令牌以 `?token=` 传递（服务端只对该前缀放行）
* 播放器使用 `video_player`（Android / iOS / Web / macOS）+
  `video_player_win`（Windows）；**服务端当前不提供转码链路**，
  编码不兼容时返回 `unsupported` 并说明原因（这是如实告知，不是能力缺失的掩饰）
* 亮度使用 `screen_brightness`（Android / iOS / macOS / Windows / HarmonyOS）：
  只调整**应用**亮度，因此不需要任何权限；Web / Linux 无实现，调用直接忽略

播放器能力（`MediaPlayerPage`，对齐常见桌面 / 移动播放器）：

| 能力 | 说明 |
| --- | --- |
| 操作栏自动隐藏 | 3s 无操作即收起顶部标题栏与底部控制条——播放中、暂停、缓冲、播放结束一视同仁；点击 / 滑动画面、移动鼠标或任意快捷键都会重新唤出 |
| 画面手势 | 单击：播放 / 暂停；双击左 / 右半屏：后退 / 前进 10 秒；横向滑动：拖动定位进度（满屏宽度 ≈ 整段时长，与进度条刻度一致）；左半屏上下滑动：亮度（原生插件，见下）；右半屏上下滑动：音量。手势过程有居中浮层反馈（音量 / 亮度百分比、定位目标时间） |
| 手势判定 | 单击 / 双击由 `Listener` 的原始指针事件自行判定（`kDoubleTapTimeout` / `kDoubleTapSlop` 判定窗口，单击延迟一个窗口执行）；拖动交给框架的拖动识别器。**不能用 `onTap` + `onDoubleTap`**：二者同时注册时框架会吞掉「按下不足 100ms」的快速点击（鼠标单击的典型时长），单击静默失效 |
| 亮度 | 左半屏上下滑动调用原生插件 `screen_brightness` 调整应用亮度：进入播放页读取当前亮度作为起点，离开播放页恢复原亮度；可调区间 10% ~ 100%。插件支持的平台为 Android / iOS / macOS / Windows / HarmonyOS，**Web / Linux 没有实现，调用直接忽略**（不抛给界面、不做降级补偿） |
| 布局 | 顶部标题栏与底部控制条**不叠在画面上**，收起时用 `AnimatedSize` 把高度让给视频；只有瞬时的手势浮层绘制在画面之上（Flutter Web 会为平台视图之上的内容另开一个 `flt-canvas-container` 合成层，浏览器实测可见） |
| 进度 | 进度条可拖动定位（拖动期间暂停自动隐藏），另有「后退 / 前进 10 秒」 |
| 音量 | 静音开关 + 宽屏（≥700dp）音量滑杆；窄屏只保留静音开关（移动端音量由系统按键控制） |
| 倍速 | 0.5x / 0.75x / 1x / 1.25x / 1.5x / 2x，底部按钮实时显示当前倍速；切换播放源后沿用当前倍速与音量 |
| 播放源 | 当前源常显在标题下方（「正在播放：<源名>」），「播放源」弹层列出**全部**文件并标注分集 / 片段 / 分辨率 / 大小 / 绑定来源，当前项勾选高亮，不可用项标注且不可点击 |
| 键盘 | 空格 / K 播放暂停，← → 后退 / 前进 10 秒，↑ ↓ 音量 ±5%，M 静音 |

### 6.18 桌面外壳（Windows / macOS / Linux）

`core/platform/desktop_shell.dart` 按平台条件导入（Web 用空实现，与
`storage_impl` / `discovery_transport` 同样的模式），提供：

| 能力 | 行为 |
| --- | --- |
| 托盘图标 | 使用品牌图标（Windows 用 DIB 帧的 `.ico`，macOS / Linux 用透明 PNG）；左键显示主窗口 |
| 托盘右键菜单 | 三组：`主窗口 / 开机自启（启用·禁用）`、`官网 / 帮助 / 版本号`、`退出`；官网与帮助用系统浏览器打开 |
| 关闭即最小化 | 点窗口关闭按钮只隐藏窗口，进程常驻托盘；只有托盘「退出」才真正结束进程 |
| 开机自启 | 由 `launch_at_startup` 写入系统自启项（Windows 为 HKCU `Run`）；管理页「应用配置」中的开关**仅在该能力可用时展示**，写入失败会给出失败提示 |

初始化在主进程启动阶段完成（`main.dart`），失败只记日志、不阻断应用启动
（托盘能力属于增强项，不能因为系统限制导致客户端起不来）。

---

## 7. 测试

```text
test/                       单元测试与 Widget 测试
  ├── discovery_codec_test / discovery_service_test  发现协议
  ├── rsa_crypto_test / dto_test / network_client_test
  ├── storage_test / session_manager_test / server_manager_test
  ├── resource_uri_test / novel_text_test            图片地址与正文解析
  ├── reader_dto_test / reading_repository_test      阅读器数据、进度与跨设备同步
  ├── reader_widget_test                             小说 / 漫画阅读器交互
  ├── detail_page_test                               四类内容详情页
  └── app_widget_test                                界面 + 设备尺寸适配
integration_test/           端到端测试（服务端测试桩 + 真实后端联调）
  ├── e2e_test.dart                 服务端测试桩全链路（含阅读器）
  ├── live_backend_test.dart        真实后端 Client API 联调（含阅读器）
  ├── live_ui_test.dart             真实后端 App UI 端到端（含阅读器）
  └── live_public_backend_test.dart 真实后端公开接口 + 真实刮削数据兼容
scripts/seed_e2e_content.ps1        端到端测试数据准备（测试库专用）
test_support/                       测试公共设施
```

服务端侧测试（`src/test/java`，共 593 项，其中与客户端相关的重点用例）：

```bash
# 发现协议与 UDP 收发（含周期广播）
mvn -o -B test -DskipTests=false -Dtest=DiscoveryProtocolTest,DiscoveryServerTest

# Client API 字段契约 / 免鉴权名单 / 明文密码口径 / 接口契约 / 阅读器接口
mvn -o -B test -DskipTests=false \
  "-Dtest=ClientResponseSerializationTest,ClientApiFilterWhitelistTest,ClientPlainPasswordTest,ClientSystemControllerTest,ClientContentControllerTest,ClientResourceUrlsTest,ClientTextUtilsTest"
```

其中 `ClientResponseSerializationTest` 以**显式字符串**锁定客户端 API 的下划线字段名
（`server_id` / `access_token` / `has_more` / `next_cursor` / `episode_count` /
`word_count` / `page_count` / `chapter_title` / `updated_at` …），任何字段改名都会被它拦住。

### 7.1 测试设施

* `test_support/mock_ammds_server.dart`
  完整可运行的 AMMDS 服务端测试桩：Client API 端点（含阅读进度读写 +
  `savedReadProgress` 断言快照）+ 发现协议 UDP 端点 + 与服务端一致的 RSA 公钥下发。
* `test_support/mock_http_adapter.dart`
  可脚本化的 Dio 适配器，让真实的网络层逻辑（响应解包、错误映射、拦截器）
  在离线环境下被完整测试。
* `test_support/test_app.dart`
  应用装配助手：注入内存存储、假发现传输、极短发现节奏，并提供
  `pumpUntil` / `waitReal` / `settle` / `drainTimers` 等测试时序工具。

其中 `waitReal` 在「虚拟时钟」与「真实事件循环」之间交替推进：
启动流程与发现节奏由虚拟时钟驱动，网络与存储 IO 由真实事件循环驱动，
单独使用任意一种都会让另一类永久挂起。

### 7.2 端到端覆盖链路

服务端测试桩（`integration_test/e2e_test.dart`，需 Windows 桌面）：

```text
启动 → Splash → UDP 发现服务端（真实 socket）→ 地址自动预填
     → 登录（RSA 加密密码）→ 进入主界面
     → 加载影视列表 → 打开详情 → 退出登录 → 回到登录页
     → 小说列表 → 详情 → 小说阅读器（章节切换）
     → 漫画列表 → 详情 → 漫画阅读器（翻页 / 连续模式 / 章节切换）
     → 阅读进度写入 → 同步到服务端 → 另一台「空本地存储」设备续读
```

另有「重启后会话自动恢复」与「密码错误提示」两条用例。

其中阅读进度用例用真实 HTTP 走完整链路（`ReadingRepositoryImpl` → `ClientApi`
→ 测试桩的 `/progress` 端点 → DTO 解析 → 合并判定）：设备 A 写入后断言测试桩收到
`chapter_id` / `chapter_index` / `percent`（0~1 比例），随后用**空进度文件 + 同一份会话**
模拟设备 B，断言其从服务端续读到同一章节与位置。

> 真实 UDP 下发现结果中的 host 取自**报文来源网卡**（可能是回环，也可能是局域网地址），
> 因此用例只断言「已预填且端口与测试桩一致」，不依赖具体网卡地址。

真实后端联调：

| 文件 | 覆盖内容 |
| --- | --- |
| `integration_test/live_backend_test.dart` | 真实 UDP 发现 → 方言探测（clientV1）→ 真实登录 → 会话校验 → 用户信息 → 内容列表 / 详情 / **小说章节正文** / **漫画章节图片 + 图片资源下载** |
| `integration_test/live_ui_test.dart` | 真实 App（Windows 桌面）：登录 → 小说列表 → 详情 → **小说阅读器渲染真实正文** → 漫画列表 → 详情 → **漫画阅读器加载真实图片** |
| `integration_test/live_public_backend_test.dart` | 无需账号的公开接口方言（`/api/pub/**`）：验证**真实刮削数据**兼容性（HTML 正文、仓库相对路径图片、多值海报字段） |

这些用例需要一台运行中的 AMMDS 服务端（默认 `127.0.0.1:18099`，
可用 `AMMDS_E2E_HOST` / `AMMDS_E2E_PORT` / `AMMDS_E2E_USER` / `AMMDS_E2E_PASS`
覆盖），不可达时自动跳过；库中没有对应内容时相应用例打印说明后跳过。

启动与验证步骤见 [`docs/discovery/README.md`](docs/discovery/README.md) 第 8.3 节，
测试数据准备见 `scripts/seed_e2e_content.ps1`（向**测试库**写入小说 / 漫画与图片）。

运行方式：

```bash
# 服务端测试桩全链路
flutter test integration_test/e2e_test.dart -d windows

# 真实后端联调（需先启动服务端）
flutter test integration_test/live_backend_test.dart
flutter test integration_test/live_ui_test.dart -d windows

# 公开接口方言 + 真实数据（可指向任意已有部署，无需账号）
AMMDS_E2E_PORT=18099 flutter test integration_test/live_public_backend_test.dart
```

> 端到端测试使用**真实 UDP socket** 与**真实 HTTP 服务端**，
> 只有本地存储目录被指向系统临时目录，避免污染开发环境。
> 当同网段同时存在真实服务端与测试桩时，客户端会同时发现两者（多服务端场景），
> 因此用例会显式点击目标服务端。

---

## 8. 相关文档

| 文档 | 内容 |
| --- | --- |
| [`docs/theme/README.md`](docs/theme/README.md) | 主题系统与设计令牌规范 |
| [`docs/l10n/README.md`](docs/l10n/README.md) | 国际化规范 |
| [`docs/architecture/README.md`](docs/architecture/README.md) | 分层架构与依赖规则 |
| [`docs/discovery/README.md`](docs/discovery/README.md) | 局域网发现协议 |
| [`docs/api/README.md`](docs/api/README.md) | Client API 约定 |
| [`docs/testing/e2e-report.md`](docs/testing/e2e-report.md) | 端到端测试报告（服务端接入验收） |
