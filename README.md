# 错题智慧树（cuoti_wisdom_tree）

[![CI](https://github.com/nowwsc/flutter_app/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/nowwsc/flutter_app/actions/workflows/ci.yml)

本地优先的错题学习与教材定位工具。教材解析成知识点树，错题按知识点归档，复习时可一键跳回原文定位。

技术栈：Flutter 3.50.3 / Dart 3.14.3、Riverpod、drift（SQLite，schema v5）、go_router、camera。

## 功能

- **教材导入**：PDF / EPUB / TXT / DOCX，解析章节与段落，抽取知识点树
- **错题录入**：拍照、相册、系统分享、手动输入四种入口；支持 OCR 识别
- **错题诊断**：错误类型归类、知识点定位、变式题训练
- **复习**：复习队列与状态机，题干/答案可跳回教材原文
- **检索**：全文检索
- **同步与备份**：WebDAV 同步、整库备份与恢复（含未完成草稿）
- **草稿恢复**：录入页防抖自动保存，进程被杀后重进可恢复
- **AI 可选**：未配置模型时全部主流程仍可用，相关能力自动降级

## 目录结构

```
lib/
  core/        # 数据库、依赖注入、路由、主题、通用组件
  features/    # library(教材) / capture(录入) / structure(结构) / review(复习)
               # diagnosis(诊断) / qa(问答) / search(检索) / sync(同步) / settings
  services/    # parser / ocr / ai / backup / share / capture
assets/prompts # 各 AI 场景的提示词模板
test/          # 单元与 widget 测试（63 个测试文件）
```

## 环境要求

- Flutter 3.50.3（Dart 3.14.3），固定版本，请勿随意升级
- 仅构建 Linux 时需要系统依赖：`libgtk-3-dev`、`libsecret-1-dev`、`ninja-build`、`pkg-config`
- 国内网络可选用镜像：

```bash
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

## 开发

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d linux
```

修改 `lib/core/db/tables.dart` 后需重新生成 drift 代码：

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 下载安装包（免装 Flutter）

推送 `v*` 标签会触发 Release 工作流，自动构建并上传到 [GitHub Releases](https://github.com/nowwsc/flutter_app/releases)：

- `cuoti-wisdom-tree-linux-x64-<tag>.zip` —— Linux 桌面（解压后运行 `bundle/cuoti_wisdom_tree`）
- `cuoti-wisdom-tree-android-<tag>.apk` —— Android 侧载安装（debug 签名，个人使用可直接装）

打 tag 方式：

```bash
git tag v0.1.0
git push origin v0.1.0
```

## 构建

```bash
# 系统依赖（仅当 CMake 报 GTK 缺失；装完需清旧缓存）
sudo apt-get install -y libgtk-3-dev libsecret-1-dev ninja-build pkg-config
rm -rf build/linux

flutter build linux --debug
flutter build apk
flutter build macos      # 需在 macOS 上执行
flutter build windows    # 需在 Windows 上执行
```

## 数据库迁移

- 当前版本 `latestVersion = 5`，v5 新增 `draft` 草稿表
- 迁移逻辑集中在 [database_migrations.dart](lib/core/db/database_migrations.dart) 的 `_steps`，按版本号递增执行
- **新增表必须同时升 `latestVersion` 并补迁移 SQL**，不能只依赖 `onCreate` 建表，否则老用户升级会报 `no such table`
- 手写的迁移 SQL 必须与 drift 生成的 DDL 保持一致（列顺序、默认值、索引语句）
- 迁移测试覆盖 v1→v5 全链与 v4→v5 直迁，见 [app_database_test.dart](test/core/db/app_database_test.dart)

## 发布检查清单

- [x] 数据库迁移在旧版本数据上执行成功（v1→v5 全链、v4→v5 直迁）
- [x] 导出与恢复往返一次无差异
- [x] 密钥未出现在日志与同步包中
- [x] AI 关闭时全部主流程可用
- [x] 删除操作均可撤销（3 秒撤销窗口）
- [x] 崩溃后重进能恢复未完成的解析与草稿

## 支持平台

Android、Linux、macOS、Windows（未包含 iOS 与 Web）。
