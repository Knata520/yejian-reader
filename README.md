# 页间 · Yejian Reader

A local-first offline ebook reader for **Windows** and **Android** built with Flutter, supporting **EPUB / TXT / PDF**. Your library, reading progress, bookmarks, excerpts, and reading statistics are stored locally on-device, with optional on-demand online cover lookup, text-selection translation / morphological analysis, and encrypted LAN sync.

- **Formats**: EPUB (offline `foliate-js`, including vertical RTL Japanese books with furigana stripping & horizontal swipe), large GBK/UTF-8/UTF-16 TXT, and PDF (`pdfrx` / PDFium).
- **Reading & Translation**: Immersive cutout-aware Android layout, 3 themes (Light / Sepia / Dark), single/dual column on desktop, quick translation, DeepL, and OpenAI-compatible literal translation + 3-part morphological analysis (`【原文】/【译文】/【逐词与读法】/【语法分析】`) with offline cache.
- **LAN Sync**: Multi-interface UDP discovery, QR pairing, manual IPv4 pairing, HMAC-signed HTTP sync, conflict resolution, and per-book / batch pull with live byte progress.
- **License**: [MIT License](LICENSE)

---

Windows 和 Android 共用的本地优先离线阅读器（Flutter），支持 **EPUB / TXT / PDF**。书库、阅读进度、书签、摘录与阅读统计全部保存在本机；在线封面、划词翻译 / 词法解析与局域网同步按需使用。

## 核心功能

- **导入与受管书库**：选择 EPUB、TXT 或 PDF 导入，Windows 支持将文件拖入书库窗口。书籍按 SHA-1 去重并复制到受管书库目录，Windows 设置页支持将 `books/` 与 `covers/` 迁移到自定义目录。
- **双模式删除与系列整理**：支持封面墙 / 列表切换、排序与搜索；支持多选批量加入系列、小数卷序号。区分「仅清理本机文件（保留记录与进度）」和「从书库彻底移除（双端同步墓碑）」，重新导入同文件可恢复记录。
- **阅读与竖排适配**：
  - 打开自动恢复上次位置，支持左右滑动、连续滚动、无动画切换与三套主题（白色 / 淡米黄 / 黑色），桌面宽屏支持单/双栏切换与自定义 TTF/OTF 字体导入。
  - 原生适配日文等竖排（RTL）EPUB：保留原书竖排排版，支持向右滑下一页 / 向左滑上一页，选词自动剥离 `<rt>/<rp>` 振假名并锁定页面防止原生选区自动滚屏跳页。
  - Android 阅读页支持短边挖孔沉浸全屏、点击屏幕中央呼出/收起浮层顶栏、常驻紧凑底栏时间与进度，并可选开启音量键翻页；Windows 支持方向键、`PgUp`/`PgDn`、`Space`、滚轮翻页及 `Ctrl+T` 快捷翻译。
- **划词翻译与词法解析**：
  - 支持免 Key 快捷翻译、DeepL 与 OpenAI 兼容接口；API Key 保存在系统级安全凭据库（Windows Credential Manager / Android Keystore），命中本机缓存时离线秒出。
  - 区分「翻译」（严格输出目标语言纯译文）与「词法解析」（客户端附【原文】对照 + 【译文】+ 【逐词与读法（含日语汉字平假名）】+ 【语法分析】），结果区右上角支持一键跳过缓存重译。
- **在线封面**：内置 Open Library 查询，在设置中配置 Google Books API Key 后可同时检索 Google Books 封面，也支持本地选图或生成纯色排版封面。
- **局域网同步**：一端开启接收后展示 6 位配对码与二维码（HTTP TCP `47800` + 多网卡 UDP 广播 `47801`），另一端支持自动发现、Android 扫码或手动输入 IPv4 连接；同步使用 HMAC 短期会话签名，支持进度冲突二选一、双向封面同步，以及单本 / 批量拉取缺失书籍并实时展示书名、本数与字节进度。

## 构建与测试

使用 Flutter `3.50.2`。Windows 需 Visual Studio 2022（C++ 桌面开发与 MSVC ATL 组件）、NuGet CLI 与 WebView2 Runtime；建议在纯英文路径下执行 Windows Release 编译。

```powershell
flutter pub get --enforce-lockfile
dart run build_runner build --delete-conflicting-outputs
flutter analyze --no-pub
flutter test --no-pub
node --test test/epub_bridge_test.mjs
flutter build windows --release --no-pub
```

Windows 编译产物位于 `build/windows/x64/runner/Release`，可使用 Inno Setup 6 编译 `tool/windows-installer.iss` 生成安装程序。

Android 构建使用 JDK 17、Android API 36、Build Tools 36.0.0 与 NDK 28.2.13676358：

```powershell
flutter build apk --release --no-pub
```

## GitHub Actions 与发布

仓库内置 [.github/workflows/build.yml](.github/workflows/build.yml)（**Release builds**）：
- `push` / `pull_request` 时自动运行静态分析、Flutter 单元/Widget 测试、Node EPUB 桥接测试并构建 Windows x64 ZIP / 安装程序与 Android Release APK；
- 推送 `v*` 标签（例如 `v1.0.0`）时，自动创建 GitHub Release 并附带双端构建产物；
- Android 发布签名支持通过仓库 Secrets 传入 `ANDROID_KEYSTORE_BASE64`、`ANDROID_STORE_PASSWORD`、`ANDROID_KEY_ALIAS` 与 `ANDROID_KEY_PASSWORD`；未配置时自动使用测试签名。

## 自动化测试覆盖

- **Node / Chromium 桥接测试**（`test/epub_bridge_test.mjs`）：覆盖 EPUB 滚动上报与重排保护、中央/边缘点击、选区抑制翻页与非程序滚动锁死、竖排正值 `scrollTop` 分页与真实 Chromium 竖排手势/动画/跨章恢复。
- **Dart 单元与 Widget 测试**（`test/`）：覆盖 TXT 多编码与千万字切章定位、畸形 EPUB 容错与回滚、SQLite Schema 约束、书库迁移与双模式删除、HTTP 局域网同步（HMAC 配对、系列对齐、封面同步容错、进度冲突、会话去重、墓碑传播与字节拉取进度）、翻译缓存隔离/重译/流式解析、阅读页沉浸布局与划词卡片交互。

## 第三方组件与许可证

- 本项目基于 [MIT License](LICENSE) 开源。
- 离线 EPUB 引擎来自 [foliate-js](https://github.com/johnfactotum/foliate-js/tree/78914aef4466eb960965702401634c2cb348e9b1)（MIT License），许可证随 `assets/foliate/vendor/` 分发。
- PDF 渲染与文本处理使用 `pdfrx` / PDFium；数据库使用 Drift 打包 SQLite；Android WebView 兼容补丁说明见 [OFFLINE_READER_PATCH.md](third_party/flutter_inappwebview_android/OFFLINE_READER_PATCH.md)（Apache-2.0）。
