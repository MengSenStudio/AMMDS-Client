# AMMDS-Client

AMMDS 服务端的跨平台客户端（Flutter）。

定位是**内容预览与使用端**：只负责服务发现、登录认证、数据获取、内容展示与交互，
不承担任何服务端管理能力。覆盖影视 / 演员 / 小说 / 漫画四类内容，
含小说与漫画阅读器（跨端续读）、影视播放与能力协商，以及桌面端托盘、开屏与多语言。

> 本文档面向开发人员。服务端与整体项目见 [AMMDS](https://github.com/QYG2297248353/AMMDS)。

## 一、基本信息

| 项 | 值 |
| --- | --- |
| 包名 | `ammds_client` |
| 版本 | `pubspec.yaml` 的 `version`（安装包命名只取 `+` 之前的部分） |
| 语言 / SDK | Dart `^3.13.3`，Flutter stable（开发验证于 3.47.4） |
| 目标平台 | Android、Windows、Linux、macOS、iOS、Web（PWA） |
| 接口 | AMMDS 服务端 `/api/client/v1/*`（无状态 Bearer JWT） |

### 技术栈

| 类别 | 选型 |
| --- | --- |
| 状态 / 依赖注入 | `flutter_riverpod` |
| 路由 | `go_router` |
| 网络 | `dio`（拦截器负责令牌注入、刷新与错误归一） |
| UI 组件库 | `tdesign_flutter`（`third_party/` 下带兼容补丁） |
| 本地存储 | `path_provider` + 安全存储（令牌）/ 偏好存储（配置） |
| 桌面能力 | `tray_manager`、`window_manager`、`launch_at_startup` |
| 播放 | `video_player`（+ `video_player_win`） |
| 其它 | `crypto`（密码加密）、`intl`（i18n）、`url_launcher`、`screen_brightness` |

### 能力现状

已实现：跨平台工程骨架、主题与深色模式、中英双语、网络层（超时 / 重试 / 错误归一 / 日志脱敏）、
本地存储分层、**局域网服务发现（探测 + 周期广播双模式）**、服务端选择与手动配置、
**接口方言自动探测**、登录认证、双令牌管理与续签、启动引导与路由守卫、
开屏页（官方 / 广告两种形态）、主界面响应式导航、四类内容列表与详情、
小说阅读器（翻页 / 滚动、版心 / 配色 / 沉浸式）、漫画阅读器（翻页 / 连续滚动 / 缩放）、
阅读进度跨设备同步、封面与章节图片经服务端代理、官方推送通告、影视播放与能力协商、
桌面外壳（托盘 / 最小化到托盘 / 开机自启）、管理模块、多设备尺寸适配（360dp ~ 1920dp）。

尚未实现：离线下载、收藏。

## 二、项目架构

分层：**功能层 → 领域层 ← 数据层**，依赖方向单向朝内。

```text
lib/
├── app/           应用装配：路由、主题、启动引导、依赖容器（app_container.dart）
├── core/          与业务无关的基础设施
│   ├── constants/   常量（含发现协议常量）
│   ├── discovery/   局域网服务发现：协议编解码、传输层、发现服务
│   ├── errors/      异常类型
│   ├── l10n/        多语言（arb 词条 + 生成代码）
│   ├── logging/     日志
│   ├── network/     Dio 客户端与拦截器（鉴权、日志）
│   ├── platform/    平台差异（桌面外壳等）
│   ├── storage/     偏好存储与安全存储
│   ├── theme/       主题
│   └── utils/       工具（资源地址解析等）
├── data/          数据层
│   ├── api/         接口实现（含两套方言）
│   ├── dto/         JSON 模型与到实体的映射
│   └── repositories/  仓库实现
├── domain/        领域层（不依赖 Flutter）
│   ├── entities/    实体
│   ├── repositories/  仓库接口
│   └── services/    领域服务（会话管理、服务端管理、启动引导）
├── features/      功能层（按页面组织）
│   ├── auth/        启动 / 登录 / 服务端选择
│   ├── home/        主框架与导航
│   ├── media/       影视（含播放器）
│   ├── people/      演员
│   ├── novel/       小说与阅读器
│   ├── comic/       漫画与阅读器
│   ├── management/  管理
│   └── splash/      开屏
└── shared/        跨功能复用：布局、状态组件
```

`lib/app/app_container.dart` 是**唯一的依赖装配点**（Riverpod provider 集中在此），
读代码时从这里入手最快。

## 三、环境要求

* **Flutter stable**，`flutter doctor` 无阻塞项
* **Android 构建**：Android SDK（`platform-tools`、`platforms;android-36`、
  `build-tools;36.0.0`、`ndk;28.2.13676358`），以及 **JDK 17~21**
* **Windows 构建**：Visual Studio 的「使用 C++ 的桌面开发」工作负载
* 受限网络下 Gradle 拉依赖会失败（Maven Central 会把部分构件 301 到 GitHub releases），
  可用打包脚本的 `-Proxy` 参数

> **JDK 必须是标准 JDK 17~21。** AGP 的 `JdkImageTransform` 依赖 `jlink`，
> GraalVM 发行版与 JRE 都不带 jmods，会直接构建失败。`scripts/build_installer.ps1`
> 会自动检查并挑选合适的 JDK。

## 四、常用命令

在仓库根目录执行。

### 日常开发

| 目的 | 命令 |
| --- | --- |
| 拉依赖 | `flutter pub get` |
| 静态检查 | `flutter analyze` |
| 跑单元 / 组件测试 | `flutter test` |
| 跑单个测试文件 | `flutter test test/resource_uri_test.dart` |
| 生成多语言代码 | `flutter gen-l10n`（改了 `lib/core/l10n/arb/*.arb` 后必须重跑并提交生成结果） |
| 开发运行 | `flutter run -d <device>`（`flutter devices` 查可用设备） |
| 实时日志 | `flutter logs` |

### 构建与出包

推荐用一键脚本，产物统一落在 `dist/`，命名遵循
`AMMDS-{系统类型}-{全架构all/指定架构}-{版本号}.{扩展类型}`：

```powershell
# 全部平台（Android + Windows）
pwsh -File scripts\build_installer.ps1

# 只出 Android；-Clean 先 flutter clean；-Proxy 供受限网络下 Gradle 使用
pwsh -File scripts\build_installer.ps1 -Targets android -Clean -Proxy http://127.0.0.1:7897
```

脚本产出：

```text
dist/AMMDS-Android-all-<版本>.apk          通用包（覆盖全部 ABI）
dist/AMMDS-Android-arm64-v8a-<版本>.apk    按 ABI 拆分的分包（体积最小）
dist/AMMDS-Android-armeabi-v7a-<版本>.apk
dist/AMMDS-Android-x86_64-<版本>.apk
dist/AMMDS-Windows-all-<版本>.zip          Windows 绿色包（必须整体分发）
```

也可以直接用 Flutter 命令：

```powershell
flutter build apk --release --split-per-abi   # 按 ABI 分包
flutter build apk --release                   # 通用包
flutter build windows --release
```

> Windows 绿色包只打包运行期文件（脚本会剔除 `kernel_blob.bin` 与 `.pdb`）。
> 直接压 `build/windows/x64/runner/Release` 会把调试产物打进去，体积翻三倍。

## 五、关键设计

### 5.1 服务端发现（唯一需要服务端配合的协议）

服务端在 UDP `47823` 收探测、向 `47824` 发周期广播；客户端绑定 `47824` 接收应答与广播。

探测目标包含：受限广播 `255.255.255.255`、回环、**各网卡的定向广播地址**，
以及**已保存服务端地址的单播探测**。

最后一项是有意为之：企业 Wi-Fi、Mesh、部分路由器策略会丢弃广播而单播仍然通，
点名探测以前连过的地址，这类网络里也能重新发现服务端（首次使用仍只能靠广播，
因为那时还没有任何已知地址）。

安卓侧清单里声明了 `INTERNET` 与 `CHANGE_WIFI_MULTICAST_STATE`，并在运行期申请
`MulticastLock`（Wi-Fi 驱动默认过滤入向广播 / 组播报文）。**注意**：Android 17（API 37）
起局域网访问还需要 `android.permission.ACCESS_LOCAL_NETWORK`，升级 `targetSdk` 时
必须一并处理（该权限在 API 36 及以下不存在）。

协议与排障细节见 [docs/discovery/README.md](docs/discovery/README.md)。

### 5.2 图片与封面：一律由服务端代理

客户端**不直接请求远端图片**，避免防盗链、被墙与跨域三类问题：

| 服务端返回 | 客户端改写为 |
| --- | --- |
| 远端 `http(s)://...` | `/api/client/v1/resource/proxyImage?url=<编码后>&token=<JWT>` |
| 仓库内相对路径 `data/...` | `/api/pub/resource/image?path=<编码后>` |
| 服务端自身地址 | 原样使用（不重复代理） |

改写集中在 `lib/core/utils/resource_uri.dart`；令牌来源仍是会话层，
由 `app_container` 注入到 `ResourceUri.accessTokenReader`。

图片由 `Image.network` 加载、**无法自定义请求头**，所以令牌走 `?token=`，
与服务端既有的 `/api/client/v1/media/files?token=` 口径一致。

> 因此客户端依赖较新的服务端：旧服务端没有这个路径，图片会显示占位图。

### 5.3 两套接口方言

服务端同时存在公开接口与客户端接口，字段风格不同。方言识别与适配在
`lib/data/api/server_dialect.dart` 与具体 `ServerApi` 实现中完成，上层不感知差异。

### 5.4 令牌与续签

访问令牌 + 刷新令牌双令牌；刷新由 `AuthInterceptor` 与 `SessionManager` 共同保证
「并发只刷新一次」（共享 Future 单飞），并在 401 时刷新后重放一次请求；
会话失效则清理状态并跳回登录页。

### 5.5 阅读器与进度

小说与漫画共用阅读进度模型，进度上报服务端以支持跨设备续读（后写者胜）。
图片型内容按需加载并缓存，失败时展示占位与重试。

### 5.6 多设备布局

同一套页面按宽度切换形态（底部导航 / 侧边导航，单列 / 分栏），
断点逻辑集中在 `shared/layouts` 与 `lib/app`；`test/app_widget_test.dart`
覆盖多种设备尺寸的「布局无溢出」断言。

## 六、测试

```powershell
flutter analyze          # 静态检查（应为 0 issue）
flutter test             # 单元 + 组件测试
flutter test integration_test/e2e_test.dart -d <device>   # 端到端
```

| 目录 | 用途 |
| --- | --- |
| `test/` | 单元与组件测试：协议编解码、DTO 映射、仓库、会话、资源地址、页面渲染与多尺寸布局 |
| `integration_test/` | 端到端：`e2e_test.dart`（测试桩全链路）、`live_backend_test.dart`（真实后端联调）、`live_public_backend_test.dart`（公开接口方言 + 真实数据）、`live_ui_test.dart` |
| `test_support/` | 测试设施：`mock_ammds_server.dart`（服务端桩）、`mock_http_adapter.dart`、`test_app.dart` |

联调类测试需要先启动 AMMDS 服务端；`scripts/seed_e2e_content.ps1` 可准备测试数据。
测试矩阵与端到端报告见 [docs/testing/](docs/testing/)。

## 七、代码规范

* `flutter analyze`（`analysis_options.yaml` + `flutter_lints`）必须零告警；
* 多语言词条在 `lib/core/l10n/arb/`，改动后提交生成的 `lib/core/l10n/generated/`；
* 注释与文档用中文，并写清「为什么」而不是复述「做了什么」。

## 八、相关文档

| 文档 | 内容 |
| --- | --- |
| [docs/architecture/README.md](docs/architecture/README.md) | 架构分层与依赖规则 |
| [docs/discovery/README.md](docs/discovery/README.md) | 发现协议与排障 |
| [docs/api/README.md](docs/api/README.md) | 接口契约与字段口径 |
| [docs/testing/](docs/testing/) | 测试矩阵与端到端报告 |
| [docs/l10n/README.md](docs/l10n/README.md) | 多语言流程 |
| [docs/theme/README.md](docs/theme/README.md) | 主题与设计令牌 |
| [AMMDS 主仓库](https://github.com/QYG2297248353/AMMDS) | 服务端、协议与部署 |

## 九、许可

私有仓库，随 AMMDS 项目，保留所有权利。
