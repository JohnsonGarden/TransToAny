# TransToAny

[![macOS build](https://github.com/JohnsonGarden/TransToAny/actions/workflows/macos.yml/badge.svg?branch=main)](https://github.com/JohnsonGarden/TransToAny/actions/workflows/macos.yml)
[![Preview v0.1.2](https://img.shields.io/badge/preview-v0.1.2-d1244f)](https://github.com/JohnsonGarden/TransToAny/actions/runs/50030076189/artifacts/17104446686)
[![macOS 14+ · Apple Silicon](https://img.shields.io/badge/macOS%2014%2B-Apple%20Silicon-555555?logo=apple)](https://github.com/JohnsonGarden/TransToAny#first-transfer)
[![Swift + Rust](https://img.shields.io/badge/Swift%20%2B%20Rust-native-F05138)](https://github.com/JohnsonGarden/TransToAny#build-and-test)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

**USB file transfers between Mac and Android.** Browse your phone, send a folder from Finder or save a batch to your Mac. See the current file, transfer speed, time remaining and estimated finish time in one window.

[简体中文](README.zh-CN.md) · [Download 0.1.2 · Apple Silicon](https://github.com/JohnsonGarden/TransToAny/actions/runs/50030076189/artifacts/17104446686) · [Build history](https://github.com/JohnsonGarden/TransToAny/actions/workflows/macos.yml) · [Report an issue](https://github.com/JohnsonGarden/TransToAny/issues)

![TransToAny showing a simulated transfer](docs/transtoany-en.png)

## First transfer

1. On **Apple Silicon running macOS 14 or later**, use the download link above or open a successful run in Build history and download the **TransToAny** artifact. GitHub requires sign-in and artifacts expire. Extract the ZIP. In the extracted directory run `shasum -a 256 -c TransToAny.dmg.sha256`. Open the DMG and drag TransToAny to Applications. The preview is ad hoc signed and has no Apple notarization. Build from source if you prefer.
2. Quit other phone transfer clients, connect one unlocked phone with a USB data cable and select **File transfer** in Android’s USB notification. Allow access. Choose **EN** in the upper right and click **Reconnect** if needed. No USB debugging, companion app or account is needed to transfer files.
3. Pick storage on the left. Double-click a folder to open it. Click the folder name above the list to jump to a parent. At the storage root, the name is a simple label.
4. Drag files or folders in from Finder to upload. To download, select phone items and click **Save to Mac** or double-click a file. Check the save location in the sidebar. Eject when idle.

| Action | Shortcut |
| --- | --- |
| Send to phone / save to Mac | ⌘U / ⌘D |
| Search this folder | ⌘K |
| Go up / refresh | ⌘↑ / ⌘R |
| Create a folder | ⇧⌘N |

Right-click for rename or permanent file deletion. Deletion skips the Trash. Folder navigation, file actions and dialogs follow the selected theme. File and destination pickers use macOS panels.

<details>
<summary>Preview folder navigation, file actions and dialogs across three themes (Chinese UI)</summary>

<img src="docs/transtoany-trail-parasol.png" width="49%" alt="Folder menu">
<img src="docs/transtoany-actions.png" width="49%" alt="File actions">
<img src="docs/transtoany-rename-monochrome.png" width="49%" alt="Rename">
<img src="docs/transtoany-delete-rose.png" width="49%" alt="Confirm deletion">

</details>

## Before moving important files

Try a copy first. This preview processes one batch at a time. A name collision stops the batch. Downloads use a temporary file, a length check and an exclusive rename. Uploads check phone metadata. These checks do not compare content hashes. Cancellation can leave incomplete files on Android, and transfers cannot resume. Compatibility across devices and transfers over 4 GB still need hardware testing. History holds up to 100 records in memory until quit.

## Build and test

With Xcode Command Line Tools and Homebrew installed, run `bash Build.command` in the repository. It offers to install missing Rust and libmtp dependencies, then builds and verifies `dist/TransToAny.dmg`. Run `bash Scripts/test.sh` for Rust and simulated device tests. Add `--probe` to open a session on a connected phone. CI runs the executable from the mounted image and renders the SwiftUI interface with fixture data.

## Acknowledgments

Thank you to **[Ganesh Rathinavel](https://github.com/ganeshrvel)**, creator of **[OpenMTP](https://github.com/ganeshrvel/openmtp)**, and its contributors for making Android transfers on macOS easier. Their work on device sessions, storage discovery and transfer progress informed this project. TransToAny uses an independent SwiftUI interface, a Rust transfer engine and a small C adapter. No OpenMTP source or binaries are bundled.

The three themes and interaction patterns draw on [LaunchAnything](https://github.com/JohnsonGarden/launchanything).

## License

TransToAny is [MIT licensed](LICENSE) © 2026 JohnsonGarden. The bundled libmtp and libusb dynamic libraries retain their LGPL-2.1-or-later licenses. See [Notices](Notices/), the app’s `Contents/Resources/Notices` directory and the **Library-sources** artifact from the same build.
