# Freedom Messaging

基于 Pixso《Freedom Messaging App》的 Flutter 消息应用，包含引导和账户、会话与附件、联系人、音视频通话，以及个人资料和设置。Pixso 的 `Main Design` 有 192 张画板，应用通过 48 种界面状态和五套配色实现这些画板。头像、品牌标志、相册和通话背景来自提供的设计。[画板与截图索引](docs/SCREENS.md)

## 主要界面

以下图片来自本机 BlueStacks Android 模拟器上的 Flutter 渲染。截图使用 Pixso 的 375 × 812 视口。

| 聊天列表 | 对话与附件 | 联系人 |
| --- | --- | --- |
| <img src="docs/screenshots/lightGreen/chats.png" alt="绿顶栏的聊天列表" width="210"> | <img src="docs/screenshots/light/message.png" alt="聊天消息与语言选择入口" width="210"> | <img src="docs/screenshots/light/people.png" alt="联系人列表" width="210"> |

| 注册 | 视频通话 | 深色设置 |
| --- | --- | --- |
| <img src="docs/screenshots/light/signUp.png" alt="注册表单" width="210"> | <img src="docs/screenshots/light/video.png" alt="视频通话演示画面" width="210"> | <img src="docs/screenshots/dark/settings.png" alt="深色模式设置" width="210"> |

截图的并排排版参考了 [StreameroStreaming README](https://github.com/282207134/StreameroStreaming/blob/main/README.md)。

## 功能范围

| 模块 | 可操作内容 |
| --- | --- |
| 账户 | 引导、手机号和密码表单校验、演示短信验证、重置密码与选择内置头像 |
| 聊天 | 最近和在线列表、搜索、长按管理会话、发送文字、选择图片和表情、复制、转发、编辑及删除自己的文本 |
| 联系人与通话 | 查找和添加演示联系人、查看呼叫历史、切换音频、视频和多人视频演示界面 |
| 个人资料与设置 | 编辑资料、切换五种外观、修改隐私选项、解除屏蔽、查看常见问题和退出 |

登录可使用任意有效格式的手机号和至少六位的密码，注册和重置流程接受演示验证码 `1234`。聊天、个人资料、通话记录和偏好保存在当前运行会话中。认证、短信、消息同步、音视频、相机、语音播放和翻译均为本地界面演示。

## 项目结构与架构

```text
lib/
├─ main.dart                 Flutter 入口
├─ app.dart                  MaterialApp、主题、返回栈、页面分发
├─ core/
│  ├─ session.dart           界面枚举、会话状态和演示数据
│  └─ ui.dart                色板、页眉、底栏、头像、表单和按钮
└─ features/
   ├─ account.dart           引导、登录、注册和验证
   ├─ directory.dart         聊天列表、联系人、通话记录和搜索
   ├─ conversation.dart      消息、附件、相册、相机和语言选择
   ├─ call.dart               音频和视频通话演示
   └─ profile.dart            资料、设置、隐私和帮助
assets/
├─ fonts/                    Inter 与 SIL Open Font License
└─ pixso/                    设计素材，按界面用途命名
android/                     Android 构建入口
web/                         Flutter Web 预览入口
test/                        表单、聊天和设置交互测试
integration_test/            Android 逐画板渲染与截图测试
test_driver/                  将实际渲染截图写回项目
tool/capture.ps1              从现有 Android 设备导出截图
docs/                        截图和画板索引
```

`FreedomApp` 监听 `Session`，按界面枚举分发到各功能模块。功能页从会话读取联系人、消息和偏好，交互更新会话后由 Flutter 刷新界面。五套外观共用控件与布局，由色板提供深浅背景和白色、绿色、深色顶栏。搜索键盘、消息菜单、附件选择和呼叫阶段在同一组原生 Flutter 组件中切换。参考稿使用 Inter，部分图标以 Flutter 的 Material 图标绘制。

## 运行与验证

[下载 Android 演示 APK](dist/FreedomMessaging.apk)。安装包包含 ARM64 和 x86_64，使用调试密钥签名。在现有 BlueStacks Android 11 x86_64 实例上完成安装、启动及登录冒烟测试，并通过 192 张画板渲染测试。ARM64 已完成打包，设备验证在 x86_64 模拟器上完成。

本项目使用 Flutter 3.47.7 和 Dart 3.13.5。Android 工程使用 Gradle 8.14、AGP 8.13.1 及 Kotlin 2.2.20，与本机 Flutter Android 构建兼容。

```powershell
flutter pub get
flutter devices
flutter run -d 127.0.0.1:5555
```

可用其他已连接设备 ID 替换 BlueStacks 的 ID，也可以运行 `flutter run -d chrome`。从 Profile → Settings 点击 Dark mood 一行可以选择外观。

```powershell
flutter analyze
flutter test --concurrency=1 --plain-name "sign in, find a contact and send a message" test/widget_test.dart
flutter test --concurrency=1 --plain-name "change appearance and update privacy" test/widget_test.dart
pwsh -File tool/capture.ps1 -Device 127.0.0.1:5555
```

本机 Windows 测试运行器偶尔在同一进程内提前退出。上面两条交互测试命令分别运行并通过。

截图测试复用已启动的 Android 设备，在应用测试进程里固定视口并准备键盘、附件等状态。脚本通过 Flutter 测试驱动把 192 张 PNG 写入 `docs/screenshots/`，无需调整设备分辨率或 DPI。
