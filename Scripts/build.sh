#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ "$(uname)" == Darwin ]] || { echo "需要在 macOS 上构建。"; exit 1; }
export MACOSX_DEPLOYMENT_TARGET=14.0
export HOMEBREW_NO_AUTO_UPDATE=1
export PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
for tool in swiftc cargo clang brew; do
  command -v "$tool" >/dev/null || { echo "缺少 $tool，请查看 README.md。"; exit 1; }
done
mtp="$(brew --prefix libmtp)"
usb="$(brew --prefix libusb)"
[[ -f "$mtp/include/libmtp.h" ]] || { echo "请先执行 brew install libmtp"; exit 1; }
bash Scripts/test.sh
arch="$(uname -m)"
stage="$(mktemp -d "$PWD/.build/pack.XXXXXXXX")"
trap 'rm -rf "$stage"' EXIT
app="$stage/AnyTransMTP.app"
bin="$app/Contents/MacOS/AnyTransMTP"
libs="$app/Contents/Frameworks"
res="$app/Contents/Resources"
mkdir -p "$libs" "$res" "$(dirname "$bin")" .build/AnyTransMTP.iconset dist
cp Native/Info.plist "$app/Contents/"
cp -R Notices "$res/"
brew list --versions libmtp libusb > "$res/Notices/Versions.txt"
swift Scripts/Icon.swift .build/AnyTransMTP.iconset
iconutil -c icns .build/AnyTransMTP.iconset -o "$res/AnyTransMTP.icns"
swiftc -swift-version 5 -target "$arch-apple-macosx14.0" -Osize -whole-module-optimization \
  -import-objc-header Native/AnyTrans.h App/*.swift .build/usb.o target/release/libanytrans.a \
  -L"$mtp/lib" -lmtp -framework SwiftUI -framework AppKit -framework CoreFoundation \
  -Xlinker -dead_strip -Xlinker -headerpad_max_install_names -o "$bin"
# Copy only the runtime libraries. Rewrite both direct and indirect install names.
cp -L "$mtp/lib/libmtp.dylib" "$libs/libmtp.dylib"
cp -L "$usb/lib/libusb-1.0.dylib" "$libs/libusb-1.0.dylib"
chmod u+w "$libs/"*.dylib
for dylib in "$libs/"*.dylib; do
  codesign --remove-signature "$dylib" 2>/dev/null || true
  install_name_tool -id "@loader_path/$(basename "$dylib")" "$dylib"
done
for obj in "$bin" "$libs/"*.dylib; do
  while IFS= read -r dep; do
    case "$dep" in
      /usr/lib/*|/System/*|@loader_path/*|@rpath/libswift*) continue ;;
      */libmtp*.dylib) target=libmtp.dylib ;;
      */libusb-1.0*.dylib) target=libusb-1.0.dylib ;;
      *) echo "未打包的动态库 $dep"; exit 1 ;;
    esac
    prefix=@loader_path
    if [[ "$obj" == "$bin" ]]; then prefix=@executable_path/../Frameworks; fi
    install_name_tool -change "$dep" "$prefix/$target" "$obj"
  done < <(otool -L "$obj" | tail -n +2 | awk '{print $1}')
  if otool -L "$obj" | tail -n +2 | grep -E '/opt/homebrew/|/usr/local/|/Cellar/'; then exit 1; fi
done
for dylib in "$libs/"*.dylib; do codesign --force --sign - "$dylib"; done
codesign --force --sign - "$app"
codesign --verify --deep --strict --verbose=2 "$app"
plutil -lint "$app/Contents/Info.plist"
# Exercise the packaged executable and bundled libraries without opening any USB sessions.
"$bin" --self-test
ln -s /Applications "$stage/Applications"
dmg="dist/AnyTransMTP-0.1.0-$arch.dmg"
hdiutil create -quiet -ov -format UDZO -volname AnyTransMTP -srcfolder "$stage" "$dmg"
hdiutil verify "$dmg"
 (cd dist && shasum -a 256 "$(basename "$dmg")" > "$(basename "$dmg").sha256")
du -sh "$app" "$dmg"
echo "已生成 $PWD/$dmg"
# Verify the actual disk image, including dynamic loading from the read-only mount.
(
  mountpoint="$(mktemp -d "$PWD/.build/verify.XXXXXXXX")"
  hdiutil attach -readonly -nobrowse -mountpoint "$mountpoint" "$dmg"
  trap 'hdiutil detach "$mountpoint"' EXIT
  mounted="$mountpoint/AnyTransMTP.app"
  codesign --verify --strict --deep "$mounted"
  binary="$mounted/Contents/MacOS/AnyTransMTP"
  test "$(lipo -archs "$binary")" = "$arch"
  "$binary" --self-test
  echo "Mounted DMG passed ($arch)"
)
