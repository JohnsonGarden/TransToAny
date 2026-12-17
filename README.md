# AnyTrans

[![Apple Silicon](https://github.com/JohnsonGarden/AnyTrans/actions/workflows/macos.yml/badge.svg)](https://github.com/JohnsonGarden/AnyTrans/actions/workflows/macos.yml)　[English](README.en.md)　·　[构建记录](https://github.com/JohnsonGarden/AnyTrans/actions/workflows/macos.yml)　·　[反馈问题](https://github.com/JohnsonGarden/AnyTrans/issues)

**用一根 USB 数据线，在 Mac 和 Android 之间互传文件。** 把访达中的文件拖进手机目录，或选择手机里的照片和视频按 ⌘D 存回 Mac。传输时可以看到当前文件、整批进度、速度、预计还要多久和几点能完成。

![AnyTrans 在 macOS 上的传输窗口](docs/anytrans-rose.png)

界面由原生 SwiftUI 视图渲染，演示使用模拟设备和样例文件。[文件浏览](docs/anytrans-browse.png) · [晴光漫野](docs/anytrans-parasol.png) · [月下墨影](docs/anytrans-monochrome.png)

## 安装预览版

本项目独立开发，与 iMobie 的同名产品无关。若「应用程序」已有同名应用，请选择保留两者，或改用其他目录。

[下载 Apple Silicon 构建包](https://github.com/JohnsonGarden/AnyTrans/actions/runs/50027217517/artifacts/17102574155)　·　[查看对应测试记录](https://github.com/JohnsonGarden/AnyTrans/actions/runs/50027217517)

1. 用有权限的 GitHub 账号登录。解压下载的 ZIP，打开 DMG，将 AnyTrans 拖到「应用程序」。运行时无需安装 Homebrew、Rust 或手机端软件。
2. 这是临时签名的开发预览版，未经 Apple 公证。若系统提示未知开发者，请先确认来源、核对下方校验值，并参考 [Apple 的说明](https://support.apple.com/zh-cn/guide/mac-help/mh40616/mac)。
3. 退出 OpenMTP，解锁手机，选择 USB「文件传输」并允许访问。首次建议用非唯一副本做小文件往返测试。

构建工件有保留期限。链接过期后可在 [Actions](https://github.com/JohnsonGarden/AnyTrans/actions/workflows/macos.yml) 选择新构建，使用其随附的校验值。

<details>
<summary>核对 0.1.1 的 DMG 和构建状态</summary>

在解压目录运行 `shasum -a 256 -c AnyTrans.dmg.sha256`。本次镜像的 SHA-256 为 `710067425f677882c0517178e16ce0d73824a9f296a37ea3c0f4e5a0b43c0bd6`。

Apple Silicon 构建机已通过 Rust 测试和 Swift → Rust → C 模拟设备往返测试。打包后会验证临时签名和磁盘镜像，挂载 DMG，检查架构并从只读镜像启动自检。原生视图测试另行链接模拟设备，覆盖三套主题、常用目录与搜索。Android 真机连接、持续传输速度和大文件兼容性仍需实测。

</details>

## 连接与传输

1. 退出 OpenMTP 和其他可能占用手机的传输工具。连接一台已解锁的 Android 手机，从 USB 通知选择「文件传输」，按手机提示允许访问。先打开应用也可以，切换模式后点「重新连接」。
2. 从侧栏选内置存储或 SD 卡。侧栏根据当前存储中的实际目录提供相机、下载、图片、视频、音乐和文档快捷入口。双击文件夹进入，点击当前目录名可跳回上级。⌘↑ 返回一层，⌘R 刷新，⌘K 搜索当前文件夹。
3. **发到手机**　把访达里的文件或文件夹拖进当前手机目录，或按 ⌘U 多选。传输前会遍历目录，忽略 .DS_Store 和以 ._ 开头的 AppleDouble 文件，遇到符号链接或特殊文件会停止。其他隐藏文件也会包含在内。
4. **存到 Mac**　左下角可更改接收位置，默认是下载目录。选中手机文件或目录按 ⌘D 即可下载。双击单个文件也会下载。文件名冲突时停止，不自动替换或合并目录。
5. ⌘⇧N 新建手机文件夹。右键可重命名，单个文件可以确认后永久删除。删除不会进废纸篓。没有提供递归删除。
6. 传输完成后点侧栏弹出图标释放设备。切换手机、拔线后重新连接。存储余量是连接时读取的快照。

## 传输时间和保护措施

Rust 预扫描整批文件，用累计字节数和单调时钟估算速率。至少每隔 250 毫秒才更新一次速率，使用约 2.5 秒的指数平滑时间常数。首秒显示「正在估算」，之后以剩余字节除以平滑速度并向上取整。同时显示当天或次日预计完成的时刻。5 秒没有新进度时改为「等待设备响应」。手机确认、目录创建、扫描和大量小文件都会影响估计，百分比达到 100% 后仍需等待结果。

下载先写同目录临时文件，核对长度并同步，再用 macOS 的排他重命名发布。取消或普通错误时清理当前临时文件。强制结束进程可能留下隐藏的 .anytrans-*.part。上传直接写手机，检查设备回报的名称、大小和位置。上述检查无法替代内容哈希。MTP 不提供可依赖的跨设备事务，传输时请避免在手机同时操作同一目录。取消依赖设备回调，可能要等待。已完成的文件和已创建的文件夹保留，失败或取消的上传可能在手机留下残片，请核对后再处理。

一次处理一批，先遇到的错误会终止整批。暂不支持断点续传、自动重连、手机拖出到访达、多设备并发或完整保留文件时间和权限。目录深度限制 96 层，每批最多 20 万项。传输记录仅在内存中保留最近 100 批。主题、语言和本机接收位置会保存到本地偏好设置。

## 验证建议

- 运行 `bash Scripts/test.sh` 做无设备测试。另加 `--probe` 可尝试连接一台手机并释放会话。模拟设备实现仅链接到测试程序。
- 首次真机验证请建立新的测试目录。先传中文名、空文件、嵌套文件夹、照片和小视频，再下载到另一个空目录。对原件和下载件运行 `shasum -a 256` 比较哈希。
- 用可丢弃的文件检查重名阻止、取消、断线、重新连接、切换存储和设备锁屏。大于 4 GB 的视频需单独在目标机型验证。当前已测的是大数值计数，并未验证真机大文件兼容性。
- 不需要时退出并移除应用，不会改动 OpenMTP、LaunchAnything 或系统 USB 配置。

## 在 Mac 上构建

面向 Apple Silicon，最低部署目标 macOS 14。建议使用较新的 Xcode Command Line Tools（Swift 6 工具链，Swift 5 语言模式）和 [Homebrew](https://brew.sh/)。Rust 建议 1.85 或更高。使用当前机器架构构建。第三方库的系统要求取决于本机安装的版本。

1. 解压后打开包含 Cargo.toml 的工程目录。双击 Build.command，或在该目录的终端运行 `bash Build.command`。
2. 若缺少 Rust 或 libmtp，脚本列出缺失项并在你确认后经 Homebrew 安装。若缺少 Apple 开发工具，可先执行 `xcode-select --install`。已有 Rust 和 libmtp 时可直接运行 `bash Scripts/build.sh`。
3. 脚本先跑测试，再编译 App、生成图标、嵌入两份动态库、执行本机临时签名、检查依赖和启动自检，最后在 dist 目录生成 DMG 与 SHA-256 文件。成功时会在访达选中 DMG。打开镜像，把 AnyTrans 拖进「应用程序」。本机构建未使用 Developer ID 签名，也未经 Apple 公证。
4. 如需清理中间产物，移除源码目录下的 target 和 .build 即可。构建工具和依赖占用的磁盘空间与 App 自身体积独立计算。脚本末尾输出 App 和 DMG 的实际占用。

仓库附带 .github/workflows/macos.yml，推送后在 macOS runner 上跑同一脚本并保存构建工件，不发布 Release。

## 实现参考

[OpenMTP 5da350b](https://github.com/ganeshrvel/openmtp/tree/5da350b69c6d0d4aed67a063498ee89c7448400a) 的 FileExplorerKalamDataSource、Kalam.js、ffi/kalam/native/kalam.go、helpers.go 和 go.mod 展示了设备通信的调用过程。应用用 Koffi 调用 Go 动态库，交由 go-mtpx 和 go-mtpfs 完成设备初始化、存储枚举、目录遍历和文件读写。上传和下载分成预处理、进度、完成三种回调，传输数据包含已用时间、速度和单文件及整批大小。

AnyTrans 的 Swift 端以串行队列调用 Rust 静态库。Rust 持有独占设备会话，管理目录树、冲突、文件描述符、回调和取消。Native/usb.c 只适配 libmtp 的 C 结构与所有权。按需查询当前目录，不缓存整部手机。没有使用 OpenMTP 的 Go 库或客户端二进制，设备兼容性需要单独测试。

视觉参考 [LaunchAnything ad2ebe0](https://github.com/JohnsonGarden/launchanything/tree/ad2ebe07ce5f03806be6bb9b8e865b08ba1f3a58) 的 src/styles.css、App.tsx、ThemeSwitch 和 LanguageSwitch。沿用 232 点侧栏、玫瑰轻语、晴光漫野、月下墨影、顶栏语言切换和 ⌘K。第三方说明见 Notices。

## 许可证

AnyTrans 的自有代码采用 [MIT 许可证](LICENSE)，版权署名为 JohnsonGarden。项目参考了 [OpenMTP](https://github.com/ganeshrvel/openmtp) 的通信架构（[MIT](https://github.com/ganeshrvel/openmtp/blob/master/LICENSE)），未嵌入其代码或二进制。

应用动态链接的 libmtp 和 libusb 保留 LGPL-2.1-or-later 许可。LaunchAnything 的 MIT 许可声明一并保留。详见 [Notices](Notices/) 和应用包内的 `Contents/Resources/Notices`。
