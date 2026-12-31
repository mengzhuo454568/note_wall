# NoteWall · AI 便签墙

> 把想法，贴成一墙。本地优先的 Android 便签应用，加一层可降级的 AI 助手，支持简体中文 / English / Tiếng Việt 三语界面。

移动应用开发 · 期末大作业（Flutter 3.x + SQLite）

## 简介

NoteWall 是一个本地优先的 Android 便签应用：把课堂笔记、待办和灵感贴成一面两列的便签墙。数据存在手机本地 SQLite（sqflite），不用注册账号；需要时可以用 AI 生成摘要、自动打标签、改写书面语、提取待办、翻译成英语 / 越南语。没有配置 API Key 时，摘要、标签、改写、待办会自动降级为本地规则，界面在结果上明确标注「本地规则」。界面支持 简体中文 / English / Tiếng Việt，主题支持 浅色 / 深色 / 跟随系统。

## 界面预览

> 以下为 Android 模拟器（Medium Phone · Android 13 / API 33）上安装 v1.0.0 APK 的运行画面。

| 引导页（三屏可滑） | 首页 · 便签墙 | 编辑页 · 自动保存 |
|---|---|---|
| ![引导页](docs/screenshots/onboarding.png) | ![首页](docs/screenshots/home.png) | ![编辑页](docs/screenshots/editor.png) |
| **AI 助手（四个动作）** | **无 Key：本地规则生成摘要** | **详情页（原文 / 译文）** |
| ![AI 助手](docs/screenshots/ai_assistant.png) | ![本地规则摘要](docs/screenshots/ai_local_result.png) | ![详情页](docs/screenshots/detail.png) |
| **搜索（命中高亮）** | **设置（模型 / 主题 / 语言 / 数据）** | **越南语界面 Tiếng Việt** |
| ![搜索](docs/screenshots/search.png) | ![设置](docs/screenshots/settings.png) | ![越南语首页](docs/screenshots/home_vi.png) |

深色模式首页：

![深色模式](docs/screenshots/home_dark.png)

## 下载安装

- **直接下载**：[Release v1.0.0 页面](https://github.com/mengzhuo454568/note_wall/releases/tag/v1.0.0) 的 Assets 里下载 `NoteWall-v1.0.0.apk`，或直接点 [APK 直链](https://github.com/mengzhuo454568/note_wall/releases/download/v1.0.0/NoteWall-v1.0.0.apk)。手机上打开并允许「安装未知来源应用」即可安装。
- **扫码下载**：用手机浏览器或相机扫下面的二维码（二维码指向 Release 里的 APK 直链）：

  ![扫码下载 NoteWall](./docs/download-qr.png)

  > 国内网络访问 GitHub 可能较慢，可等几秒或换手机浏览器重试；实在打不开时改用电脑下载 APK 再传到手机。

- 支持 Android 7.0（API 24）及以上；APK 内含 arm64-v8a / armeabi-v7a / x86_64 三种架构，约 51 MB。
- 本次只发布 Android；课程演示版使用 Android 默认 debug 签名（`signingConfigs.debug`）。

## 功能

| 模块 | 说明 |
|---|---|
| 便签 | 新建 / 编辑 / 删除 / 复制；6 种底色、标签、置顶；两列瀑布式便签墙；按标签筛选；最近修改排序 |
| 自动保存 | 编辑页 300ms 防抖自动保存，写库成功后才更新状态提示 |
| 搜索 | 标题与正文同时匹配，命中词高亮，结果按最近修改倒序；空输入显示最近 7 天 |
| AI 助手 | 生成摘要（≤60 字）/ 自动打标签 / 改写更书面 / 提取待办 / 翻译 |
| 可降级 AI | 有 Key 走 OpenAI 兼容的 `/chat/completions` 接口（15s 超时）；无 Key 时摘要、标签、改写、待办走本地规则，界面明确标注「本地规则」；翻译需要联网，不伪造结果 |
| 隐私 | AI 结果只填进编辑框，用户点「保存」后才落库；API Key 只保存在本机 SharedPreferences，不随仓库提交 |
| 三语 | 简体中文 / English / Tiếng Việt，跟随系统或手动切换；越南语增加行高、按钮不定死宽度防止截断 |
| 外观 | 浅色 / 深色 / 跟随系统三档主题 |
| 数据 | 全部便签存本地 SQLite；支持导出 / 导入 JSON（带 schema 版本号，同 id 取更新时间较新者） |

## 开发

### 技术栈与结构

- Flutter 3.x（Dart 3）、Material 3
- `sqflite` 本地数据库；`shared_preferences` 保存主题 / 语言 / 模型配置
- `http` 调用 OpenAI 兼容接口；`file_picker`、`path_provider` 负责导入导出
- `flutter_localizations` + 手写三语资源（中文 / 英文 / 越南语）
- 命名路由 + `arguments` 传参；`AppState`（ChangeNotifier）+ `AppScope`（InheritedNotifier）做主题、语言等全局状态

```
lib/
├─ main.dart                 应用入口：路由表、三语 Locale、主题
├─ app_state.dart            全局状态（主题模式、语言、引导是否完成）
├─ routes.dart               路由名常量
├─ models/                   Note、NoteTranslation、AiResult 等数据模型
├─ data/                     NoteRepository（sqflite CRUD/搜索）、SettingsStore（sp）
├─ services/                 AiService、ChatClient、PromptFactory、LocalRules 本地规则
├─ pages/                    onboarding / home / editor / detail / search / settings
├─ widgets/                  便签卡片、AI 面板、空状态等
├─ l10n/strings.dart         中 / 英 / 越三语文案
└─ theme/app_theme.dart      浅色与深色主题
```

### 本地运行

环境：Flutter 3.47+（Dart 3.13+）、Android SDK（API 36 build-tools）。

```bash
flutter pub get
flutter run -d <你的安卓设备或模拟器>
```

### 重新打包 APK

```bash
flutter build apk --release
# 产物：build/app/outputs/flutter-apk/app-release.apk
```

说明：包名 `com.example.note_wall`，版本 1.0.0（versionCode 1）。如需上架应用商店，请替换为自己的 keystore 并修改 `android/app/build.gradle.kts`。

### 测试

```bash
flutter analyze   # No issues found!
flutter test      # 14 个测试全部通过
```

- `test/widget_test.dart`：标签拆分、Note map 往返、空标题预览回退（3 个）；
- `test/logic_test.dart`：本地降级规则（摘要 / 标签 / 改写 / 待办）、Prompt 模板（摘要与翻译目标语言）、三语文案、便签颜色回退、Note 缺字段容错、NoteTranslation 读写、AiResult 成功判定与来源标注（11 个）。

### 配置 AI（可选）

应用内「设置 → 模型与密钥」可填写：

- 接口地址（默认 `https://api.openai.com/v1`，可换成任意 OpenAI 兼容服务）
- API Key
- 模型 ID（默认 `gpt-4o-mini`）

不填 Key 也能正常使用便签的全部功能，AI 面板会改用本地规则并在结果上标注「本地规则」。翻译没有可靠的本地规则，未配置 Key 时会提示先配置模型，不会伪造译文。

## 隐私

- 所有便签、标签、译文只保存在本机 SQLite（`notewall.db`），不上传到任何服务器；卸载应用即一并删除。
- 主题、界面语言、引导状态与模型配置保存在本机 SharedPreferences；API Key 只存本机，不会写入导出的 JSON，也不要提交到仓库。
- 只有在你主动使用 AI 功能且配置了 API Key 时，当前便签的标题与正文才会发送到你在「设置」里填写的接口地址（默认 OpenAI）；不配置 Key 时不发起任何 AI 网络请求。
- 应用不含统计、广告、埋点 SDK，不申请通讯录、相机、定位等敏感权限；清单中只声明了网络访问（INTERNET）。
- 导出的 JSON 文件由用户自行保存和分享；如需清除本机全部数据，可在「设置 → 数据 → 清空全部便签」执行（有二次确认）。
