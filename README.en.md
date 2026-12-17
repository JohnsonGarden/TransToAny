# AnyTrans

[简体中文](README.md) · [Apple Silicon preview](https://github.com/JohnsonGarden/AnyTrans/actions/runs/50027217517/artifacts/17102574155) · [Build and test results](https://github.com/JohnsonGarden/AnyTrans/actions/runs/50027217517)

Transfer files and folders between macOS and Android over USB. A native SwiftUI window shows the current file, batch progress, speed, remaining time and estimated finish time. Rust schedules transfers and manages safe local writes. A small C adapter connects to libmtp and libusb. No USB debugging, companion app, account or telemetry is required to use the application.

![Native file browser in the light theme with a simulated phone](docs/anytrans-browse.png)

## Get started

1. Sign in to GitHub with access to this repository and download the preview ZIP. Extract it, open the DMG and drag AnyTrans to Applications. This development build is ad hoc signed and has no Apple notarization. Only use a build whose source and integrity you can verify.
2. Quit other MTP clients. Connect one unlocked Android phone using a USB data cable, choose File transfer and allow access. Click Reconnect if needed. Use the EN button in the upper right to switch languages.
3. Choose the storage area and open a folder. Drag files or folders from Finder, or use ⌘U. Select phone items and press ⌘D to download them to the Mac folder shown on the left. Double-clicking a file downloads it. Use ⌘K to search the current folder, ⌘↑ to go up and ⌘R to refresh.
4. Review file conflicts before retrying. Duplicate names stop the batch. Downloads use a temporary file, a length check and exclusive rename. Uploads check the metadata reported by the phone. Neither check is a content hash. Confirmed deletions on Android are permanent. Cancellation can leave partial files on Android. Disconnect with the eject button when idle.

## Build and verify

Target macOS 14 or later on Apple Silicon. With current Xcode Command Line Tools and Homebrew, run `bash Build.command` to check for Rust and libmtp, run tests and create a local DMG. Run `bash Scripts/test.sh` for the simulated device tests, or add `--probe` to try opening a connected phone. The GitHub workflow also runs the bundled executable from the mounted disk image and renders all three themes using test data.

Real phone compatibility and transfers over 4 GB still need hardware verification. Test with replaceable copies first. This preview handles one batch at a time. It has no resume support. Transfer history stays in memory for the session, with up to 100 entries.

See [Notices](Notices/) for libraries and design credits. The implementation draws on the architecture of [OpenMTP](https://github.com/ganeshrvel/openmtp) and the visual language of [LaunchAnything](https://github.com/JohnsonGarden/launchanything).

## License

The original AnyTrans code is licensed under the [MIT License](LICENSE), copyright © 2026 JohnsonGarden. The bundled libmtp and libusb libraries retain their LGPL-2.1-or-later licenses. See [Notices](Notices/) and the app’s `Contents/Resources/Notices` directory. This independent project is unrelated to the similarly named iMobie product. If an app with this name already exists, keep both or install in a separate folder.
