#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MACOSX_DEPLOYMENT_TARGET=14.0
swiftc -swift-version 5 -D UI_CHECK -import-objc-header Native/AnyTrans.h App/*.swift \
  Tests/WindowCheck.swift .build/usb.o .build/mock.o target/release/libanytrans.a \
  -framework SwiftUI -framework AppKit -o .build/window-check
.build/window-check .build/previews
