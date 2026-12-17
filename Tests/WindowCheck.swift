// Built only for CI. Uses the production Browser view with deterministic local fixtures.
// The mock USB library is linked instead of libmtp. Never capture the desktop.
import AppKit
import SwiftUI

@main struct WindowCheck {
  @MainActor static func main() throws {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    app.finishLaunching()
    let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    for skin in Skin.allCases {
      let state = Workspace()
      state.model = "Pixel 9 Pro"
      state.stores = [
        Storage(id: 9, name: "内部共享存储空间", free: 102_400_000_000, capacity: 256_000_000_000)
      ]
      state.sid = 9
      let now: UInt64 = 1_797_443_400
      let names = ["Download", "DCIM", "Movies", "Pictures", "Documents", "Music", "Android"]
      let top = names.enumerated().map { index, name in
        Entry(id: UInt32(index + 1), name: name, size: 0, modified: now, folder: true)
      }
      state.shortcuts = Workspace.favoriteFolders(in: top)
      precondition(
        state.shortcuts.map(\.name) == [
          "DCIM", "Download", "Pictures", "Movies", "Music", "Documents",
        ])
      state.path = [top[1]]
      state.rows = [
        Entry(id: 11, name: "Camera", size: 0, modified: now, folder: true),
        Entry(id: 12, name: "Screenshots", size: 0, modified: now - 43200, folder: true),
        Entry(id: 13, name: "视频剪辑", size: 0, modified: now - 124800, folder: true),
        Entry(
          id: 14, name: "IMG_20261216_164252.jpg", size: 6_800_000, modified: now - 2040,
          folder: false),
        Entry(
          id: 15, name: "VID_20261216_172348.mp4", size: 3_120_000_000, modified: now - 60,
          folder: false),
        Entry(id: 16, name: "山谷 · 日落.jpg", size: 8_300_000, modified: now - 223300, folder: false),
        Entry(id: 17, name: "周末露营.mp4", size: 1_250_000_000, modified: now - 321000, folder: false),
      ]
      state.query = "mp4"
      precondition(state.visible.map(\.id) == [15, 17])
      state.query = ""
      state.busy = .download
      state.sample = Sample(
        name: state.rows[4].name, index: 2, count: 3, sent: 3_840_000_000, total: 6_000_000_000,
        speed: 48_000_000, eta: 45)
      let settings = UserDefaults(suiteName: "test.anytrans.\(skin.rawValue)")!
      settings.set(skin.rawValue, forKey: "appearance")
      settings.set(true, forKey: "chinese")
      settings.set("/Users/Shared/Downloads", forKey: "destination")
      let view = Browser(w: state).defaultAppStorage(settings).frame(width: 1130, height: 740)
      let host = NSHostingView(rootView: view)
      let rect = NSRect(x: 0, y: 0, width: 1130, height: 740)
      let window = NSWindow(
        contentRect: rect, styleMask: [.borderless], backing: .buffered, defer: false)
      window.isReleasedWhenClosed = false
      window.appearance = NSAppearance(named: skin == .monochrome ? .darkAqua : .aqua)
      window.contentView = host
      window.orderFrontRegardless()
      RunLoop.main.run(until: Date().addingTimeInterval(0.75))
      host.layoutSubtreeIfNeeded()
      host.displayIfNeeded()
      guard let bitmap = host.bitmapImageRepForCachingDisplay(in: host.bounds) else {
        fatalError("Missing rendered surface")
      }
      host.cacheDisplay(in: host.bounds, to: bitmap)
      guard let data = bitmap.representation(using: .png, properties: [:]), data.count > 15000
      else { fatalError("Empty view") }
      try data.write(to: directory.appendingPathComponent("anytrans-\(skin.rawValue).png"))
      print("Window check passed", skin.rawValue, bitmap.pixelsWide, bitmap.pixelsHigh)
      if skin == .rose {
        state.busy = nil
        state.selected = [14, 15]
        RunLoop.main.run(until: Date().addingTimeInterval(0.45))
        host.layoutSubtreeIfNeeded()
        host.displayIfNeeded()
        host.cacheDisplay(in: host.bounds, to: bitmap)
        try bitmap.representation(using: .png, properties: [:])!.write(
          to: directory.appendingPathComponent("anytrans-browse.png"))
      }
      window.orderOut(nil)
    }
  }
}
