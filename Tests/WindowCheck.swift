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
    for (skin, chinese) in Skin.allCases.map({ ($0, true) }) + [(Skin.rose, false)] {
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
      let settings = UserDefaults(suiteName: "test.transtoany.\(chinese).\(skin.rawValue)")!
      settings.set(skin.rawValue, forKey: "appearance")
      settings.set(chinese, forKey: "chinese")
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
      let suffix = chinese ? skin.rawValue : "en"
      try data.write(to: directory.appendingPathComponent("transtoany-\(suffix).png"))
      print("Window check passed", suffix, bitmap.pixelsWide, bitmap.pixelsHigh)
      state.busy = nil
      state.selected = [15]
      func capture(_ name: String) throws -> Data {
        RunLoop.main.run(until: Date().addingTimeInterval(0.38))
        host.layoutSubtreeIfNeeded()
        host.displayIfNeeded()
        host.cacheDisplay(in: host.bounds, to: bitmap)
        let png = bitmap.representation(using: .png, properties: [:])!
        try png.write(to: directory.appendingPathComponent("transtoany-\(name).png"))
        return png
      }
      if chinese {
        let browse = try capture("browse-\(suffix)")
        state.panel = .trail
        let pathMenu = try capture("trail-\(suffix)")
        precondition(pathMenu != browse)
        state.panel = .themes
        let themes = try capture("themes-\(suffix)")
        precondition(themes != pathMenu && themes != browse)
        state.dismiss()
        state.present(.remove, entry: state.rows[0])
        precondition(state.panel == nil)
        let longFile = Entry(
          id: 15, name: String(repeating: "Summer · 夏日旅行 ", count: 12) + ".mp4",
          size: state.rows[4].size, modified: now, folder: false)
        state.present(.remove, entry: skin == .monochrome ? longFile : state.rows[4])
        let deletion = try capture("delete-\(suffix)")
        precondition(deletion != browse && state.target?.id == 15)
        state.dismiss()
        precondition(state.draft.isEmpty && state.target == nil && state.panel == nil)
        state.present(.rename, entry: state.rows[4])
        precondition(state.draft == state.rows[4].name)
        let rename = try capture("rename-\(suffix)")
        precondition(rename != deletion && rename != browse)
        state.dismiss()
        if skin == .rose {
          func find<T: NSView>(_ type: T.Type, inside view: NSView) -> T? {
            if let match = view as? T { return match }
            for child in view.subviews {
              if let match = find(type, inside: child) { return match }
            }
            return nil
          }
          let table = find(NSTableView.self, inside: host)!
          let listener = find(TableClicks.Listener.self, inside: host)!
          let row = table.rect(ofRow: 4)
          let location = table.convert(CGPoint(x: row.midX, y: row.midY), to: nil)
          let click = NSEvent.mouseEvent(
            with: .rightMouseDown, location: location, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil,
            eventNumber: 1, clickCount: 1, pressure: 1)!
          state.selected = []
          let result = listener.handle(click)
          if result != nil || state.panel != .actions || state.selected != [15] {
            fatalError(
              "Click result \(result != nil), window \(click.window === window), bounds \(listener.bounds), point \(listener.convert(location, from: nil)), rows \(table.numberOfRows), row rect \(row), panel \(String(describing: state.panel)), selected \(state.selected)"
            )
          }
          precondition(
            result == nil && state.panel == .actions && state.selected == [15],
            "Table secondary click")
          print("Window check passed: right click to file actions")
          _ = try capture("actions")
          state.dismiss()
          state.present(.mkdir)
          _ = try capture("create")
          state.dismiss()
          state.path = []
          state.rows = top
          state.selected = []
          _ = try capture("root")
        }
      }
      window.orderOut(nil)
    }
  }
}
