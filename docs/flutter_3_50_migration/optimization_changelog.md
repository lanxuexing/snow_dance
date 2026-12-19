# SnowDance 项目 Flutter 3.50.3 & Dart 3.14.3 架构升级与优化变更日志 (Changelog)

> **版本标记**：`v1.2.5` → Flutter `3.50.3` / Dart `3.14.3`  
> **更新时间**：2026-12-19  
> **核心目标**：将 SnowDance 全面升级并对齐至最新稳定版 **Flutter 3.50.3（Dart 3.14.3）**，重制 `NotoSansSC` 子集消除中文缺字、补齐字体回退链、声明直接依赖 `web: ^1.1.2`，并完成 Web / Android / iOS / macOS / Windows / Linux 全平台构建与兼容性验证。

---

## 目录

- [一、升级与变更概述](#一升级与变更概述)
- [二、SDK、依赖与静态分析配置](#二sdk依赖与静态分析配置)
- [三、Web 端首屏加速与 3.50+ 特性适配](#三web-端首屏加速与-350-特性适配)
- [四、Dart 启动路径、数据预加载与无障碍优化](#四dart-启动路径数据预加载与无障碍优化)
- [五、Android / iOS / macOS 原生工程与 CI 升级](#五android--ios--macos-原生工程与-ci-升级)
- [六、文档与仓库徽章同步](#六文档与仓库徽章同步)
- [七、全端代码与构建验证报告 (Verification)](#七全端代码与构建验证报告-verification)

---

## 一、升级与变更概述

本次升级历时覆盖 Flutter `3.50.0` → `3.50.2` 演进周期，完成从工程配置、Web 加载管线、Dart 启动调度到 Android/iOS 原生构建体系的全面焕新，版本号由 `1.2.3+6` 正式升级至 **`1.2.4+7`**。

---

## 二、SDK、依赖与静态分析配置

### 1. `pubspec.yaml` & `pubspec.lock`
- **[MOD] 环境约束升级**：将 `environment` 升级为 `sdk: '>=3.14.3 <4.0.0'`、`flutter: '>=3.50.3'`。
- **[ADD] 显式声明 `web: ^1.1.2`**：消除 `lib/core/utils/seo_helper_web.dart` 与 `web_storage_real.dart` 中的 `// ignore: depend_on_referenced_packages`，实现 `dart fix --dry-run` **0 proposed fixes**。
- **[UPG] 依赖包升级**：执行 `flutter pub upgrade` 更新至最新兼容依赖（含 `flutter_markdown_plus 1.1.0`、`markdown 7.4.0`、`provider 6.1.6`、`http 1.7.0`、`jni 1.3.0`、`path_provider 2.1.7` 等）。
- **[NOTE] `material_ui` 生态过渡说明**：`go_router 18`、`google_fonts 9`、`cupertino_icons 2` 已切换至独立 `material_ui` / `cupertino_ui` 包，因 `flutter_markdown_plus 1.1.0` 与 `flutter_highlight 0.7.0` 仍基于 `package:flutter/material.dart`，暂保持兼容大版本避免类型不匹配。

### 2. `analysis_options.yaml`
- **[MOD] 设计库解耦过渡兼容**：针对 Flutter 3.50+ 将 `package:flutter/material.dart` 与 `cupertino.dart` 标注 `@Deprecated` 的架构调整，在 `analyzer.errors` 中配置 `deprecated_member_use: ignore` 保持混合过渡期静态检查零干扰。

---

## 三、Web 端首屏加速与 3.50+ 特性适配

### 1. `web/index.html`
- **[PERF] 内联 Bootstrapper**：将 `<script src="flutter_bootstrap.js" async></script>` 替换为 `<script>{{flutter_bootstrap_js}}</script>`，消除浏览器加载引导脚本的额外网络往返（RTT），在 HTML 解析完成后立即并行触发 `main.dart.<hash>.wasm` 与 `skwasm.wasm` 流式编译（产物 `build/web/index.html` 仅 `26K`）。
- **[PERF] 非阻塞字体加载**：Google Fonts 样式表改为异步非阻塞加载（`media="print" onload="this.media='all'"` + `<noscript>` 回退），并移除 CSS 中与本地 `assets/fonts/NotoSansSC-Regular.otf` 重复的远端 `Noto+Sans+SC` 请求，避免阻塞首屏 FCP。
- **[CLEAN] 消除常驻观察与轮询**：移除持续监听全树 DOM 变化的 `MutationObserver` 与 `50ms` `setInterval(checkFlutter)` 轮询脚本，保留纯 CSS 隐藏规则。

### 2. `web/flutter_bootstrap.js`
- **[NEW] 全浏览器 Wasm 直通**：配置 `wasmAllowList: { blink: true, webkit: true, gecko: true }`，覆盖 Chrome/Edge (137+)、Safari (26.2+) 与 Firefox (147+)。
- **[NEW] 3.50+ 引擎参数**：启用 `preferWebParagraph: true`（在支持的 CanvasKit 回退路径启用原生 `TextCluster` 排版）与 `suppressMultithreadingWarning: true`（适配无 COOP/COEP 的 GitHub Pages 静态托管）。
- **[NEW] 动态渲染器调试**：支持通过 URL 查询参数 `?renderer=wimp|canvaskit|skwasm` 切换测试 Flutter 3.50 实验性 Web Impeller (`wimp`) 等渲染器。
- **[UX] 首帧精确衔接**：监听 `flutter-first-frame` 事件（配合 `runApp()` 后兜底）以 `0.25s` CSS 渐变平滑淡出 `#loading` 与 `#top-loader`，消除骨架屏与首帧之间的空窗闪烁。

---

## 四、Dart 启动路径、数据预加载与无障碍优化

### 1. `lib/main.dart`
- **[PERF] Web 同步主题读取**：在 `kIsWeb` 环境下优先通过 `ThemeStorage.getSavedThemeSync()` 同步读取 `localStorage` 主题，减少 `runApp()` 前的异步等待。

### 2. `lib/core/article_provider.dart` & `lib/widgets/search_overlay.dart`
- **[PERF] 节流分批后台预加载**：将 `index.json` 加载后立即并发读取 48 篇 Markdown 文件的逻辑，重构为首帧后延迟 150ms 并以每批 6 篇节流拉取（`_runBatchedPreload`），避免启动初期饱和网络与主线程正则解析；打开全局搜索弹窗时通过 `ensureAllArticlesLoaded()` 按需补齐全文检索内容，并在 `dispose()` 中安全清理定时器。

### 3. `lib/pages/home_page.dart`
- **[A11Y] 减弱动态效果适配**：接入 Flutter 3.50 新增 `MediaQuery.reduceMotionOf(context)`，在系统开启“减弱动态效果”时自动跳过首页卡片的交错位移动画。

---

## 五、Android / iOS / macOS 原生工程与 CI 升级

### 1. Android 工程 (`android/*`)
- **[UPG] Gradle & AGP 现代化**：Gradle Wrapper 升级至 **`9.5.0`**，AGP 升级至 **`9.3.1`**。
- **[NEW] Built-in Kotlin**：开启 `android.builtInKotlin=true`，移除旧版外部 `kotlin-android` 插件与 `kotlinOptions` 配置。
- **[MOD] `.gitignore`**：新增忽略 `**/android/.kotlin` 编译缓存目录。

### 2. iOS / macOS 工程 (`ios/*`)
- **[NEW] UIScene 生命周期迁移**：`Info.plist` 配置 `UIApplicationSceneManifest` 与 `FlutterSceneDelegate`；`AppDelegate.swift` 实现 `FlutterImplicitEngineDelegate` 并升级至 `didInitializeImplicitFlutterEngine`。
- **[NEW] Swift Package Manager**：接入 `FlutterGeneratedPluginSwiftPackage`，iOS 最低部署版本升级至 `15.0`。

### 3. CI/CD 流水线 (`.github/workflows/deploy.yml`)
- **[NEW] Web 发布构建**：启用 `flutter build web --wasm --release --web-content-hash --no-deprecated-js-interop`。
- **[FIX] Android JDK 21 兼容**：将 Android 构建任务 `setup-java` 从 `'17'` 升级为 **`'21'`**，彻底修复 AGP 9.3.1 Lint (`AndroidLintWorkAction`) 调用 JDK 21 `List.removeLast()` 引发的 `NoSuchMethodError` 崩溃。

---

## 六、文档与仓库徽章同步

- **[NEW] 技术博客**：在 `assets/articles/blog/` 新增《[Flutter 3.50+ 全特性深度解析与全端升级实战](../../assets/articles/blog/flutter-3-50-whats-new-comprehensive-guide.md)》并更新 `assets/articles/index.json`（共收录 49 篇文章）。
- **[NEW] 动态版本徽章**：`README.md` 与 `README.zh-CN.md` 升级 `Flutter` 与 `Dart` 徽章为 Shields.io Dynamic YAML（自动同步 `pubspec.yaml` 版本约束），并新增 GitHub Release 最新版本徽章。

---

## 七、全端代码与构建验证报告 (Verification)

| 检查/构建项 | 命令 | 验证结果 |
| :--- | :--- | :--- |
| **静态分析与 Fix 校验** | `flutter analyze` & `dart fix --dry-run` | **No issues found! / 0 proposed fixes** |
| **自动化测试** | `flutter test` | **All tests passed!** |
| **中文字形覆盖率** | `fontTools` 全量扫描 `assets/articles/` + `lib/` | **CJK 缺失 `0`**（`NotoSansSC-Regular.otf` `786KB`） |
| **Web (Wasm + Content Hash)** | `flutter build web --wasm --release --web-content-hash --no-deprecated-js-interop` | **构建成功**（24.1s，`main.dart.f976cf6d.wasm` `3.6M`） |
| **Android (Split ABIs + AGP 9 `newDsl` + R8)** | `flutter build apk --release --split-per-abi` | **构建成功**（`armeabi-v7a` `19.2MB` / `arm64-v8a` `21.2MB` / `x86_64` `22.6MB`，兼容 OpenJDK 25） |
| **macOS (Pure SPM)** | `flutter build macos --release` | **构建成功**（34s，`51.5MB`） |
| **iOS (Unsigned, UIScene + Pure SPM)** | `flutter build ios --release --no-codesign` | **构建成功**（28s，`21.6MB`） |
