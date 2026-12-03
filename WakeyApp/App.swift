import LumiFactory
import OSLog
import ProviderStorage
import SwiftUI

/// 应用入口：单个 target、单个 bundle id，平台差异由 `#if` 隔离。
///
/// - macOS: 共享 `HostMacScenes`（状态栏常驻 + 主窗口 + 设置窗口）
/// - iOS / iPadOS: `WindowGroup` + `HostRootWindowView`（manifest 声明的共享 Tab 壳）
///
/// 装配流水线、窗口壳与生命周期协调全部由 LumiFactory 解释
/// `WakeyManifest.manifest` 执行；本文件只负责把启动器接到 SwiftUI 入口。
@main
struct WakeyApp: App {
    // delegate adaptor 必须挂在 @main 根 App 上：SwiftUI 只为根 App 安装
    // NSApplicationDelegateAdaptor。放在 body 里临时创建的嵌套结构上不会生效。
    #if os(macOS)
    @NSApplicationDelegateAdaptor private var appDelegate: HostAppDelegate
    #endif

    init() {
        #if os(macOS)
        // 禁用窗口状态恢复必须在根 App.init 写入（恢复发生在 delegate 回调之前）。
        HostAppDelegate.prepareForLaunch()
        appDelegate.bootstrapper = WakeyAssembly.bootstrapper
        Self.resetReminderStateIfRequested()
        Self.installInactiveClickProbe()
        #endif
    }

    #if os(macOS)
    /// TEMP-I2 诊断：应用未激活时点击是否到达 App、窗口是否 key。
    private static var inactiveProbeInstalled = false
    private static let inactiveProbeLogger = Logger(subsystem: "com.coffic.wakey.app", category: "InactiveProbe")

    private static func installInactiveClickProbe() {
        guard !inactiveProbeInstalled else { return }
        inactiveProbeInstalled = true
        _ = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { event in
            let window = event.window
            var lines = [
                "CLICK appActive=\(NSApp.isActive) window=\(window.map { "\(type(of: $0))#\($0.windowNumber)" } ?? "nil") key=\(window?.isKeyWindow ?? false) main=\(window?.isMainWindow ?? false) at=\(event.locationInWindow)"
            ]
            if let content = window?.contentView,
               let hit = content.hitTest(event.locationInWindow) {
                var chain: [String] = []
                var view: NSView? = hit
                var depth = 0
                while let v = view, depth < 10 {
                    chain.append("\(type(of: v))")
                    view = v.superview
                    depth += 1
                }
                lines.append("HITCHAIN " + chain.joined(separator: " < "))
                var node: NSView? = hit
                var level = 0
                while let v = node, level < 9 {
                    let r = v.convert(v.bounds, to: nil)
                    lines.append("NODE\(level) \(type(of: v)) axid=\(v.accessibilityIdentifier() ?? "-") winFrame=(\(r.minX),\(r.minY),\(r.width),\(r.height)) flipped=\(v.isFlipped)")
                    node = v.superview
                    level += 1
                }
                var probe: NSView? = hit
                while let v = probe {
                    let name = String(describing: type(of: v))
                    if name.contains("Clip") || name.contains("Document") {
                        lines.append("SCROLL \(name) bounds=\(v.bounds) frame=\(v.frame)")
                    }
                    if let scroll = v as? NSScrollView {
                        lines.append("SCROLLDOC visibleRect=\(scroll.documentVisibleRect)")
                    }
                    probe = v.superview
                }
            } else {
                lines.append("HITCHAIN none")
            }
            for line in lines {
                inactiveProbeLogger.error("\(line, privacy: .public)")
            }
            return event
        }
    }
    #endif

    #if os(macOS)
    /// TEMP-R22 测试钩子：清空 / 预置提醒插件的持久化状态。
    /// - `-wakey-reset-reminder-state`：三个提醒都从「未运行」开始。
    /// - `-wakey-seed-user-reminder-state`：预置用户截图里的状态（护眼未运行，活动+补水运行中）。
    private static func resetReminderStateIfRequested() {
        let arguments = ProcessInfo.processInfo.arguments
        let reset = arguments.contains("-wakey-reset-reminder-state")
        let seed = arguments.contains("-wakey-seed-user-reminder-state")
        guard reset || seed else { return }
        MainActor.assumeIsolated {
            let root = DefaultStorageProvider.makeDefaultDataRootDirectory()
            let pluginIDs = ["EyeCareReminderPlugin", "StretchReminderPlugin", "HydrationReminderPlugin"]
            for pluginID in pluginIDs {
                let url = root.appendingPathComponent(pluginID, isDirectory: true)
                    .appendingPathComponent("settings.plist")
                try? FileManager.default.removeItem(at: url)
            }
            guard seed else { return }
            let seeded: [String: [String: Any]] = [
                "EyeCareReminderPlugin": ["EyeCareReminderActive": false],
                "StretchReminderPlugin": ["StretchReminderActive": true],
                "HydrationReminderPlugin": ["HydrationReminderActive": true],
            ]
            for (pluginID, values) in seeded {
                let directory = root.appendingPathComponent(pluginID, isDirectory: true)
                try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                let url = directory.appendingPathComponent("settings.plist")
                if let data = try? PropertyListSerialization.data(
                    fromPropertyList: values, format: .binary, options: 0
                ) {
                    try? data.write(to: url)
                }
            }
        }
    }
    #endif

    var body: some Scene {
        #if os(macOS)
        HostMacScenes(bootstrapper: WakeyAssembly.bootstrapper).body
        #else
        WindowGroup("Wakey", id: "wakey.main") {
            HostRootWindowView(bootstrapper: WakeyAssembly.bootstrapper)
        }
        #endif
    }
}

/// 宿主级装配单例：App.init 可能被 SwiftUI 多次求值，StateObject 只保留首个
/// 实例——启动器必须经单例创建，保证视图持有的与注入 AppDelegate 的是同一个。
@MainActor
enum WakeyAssembly {
    static let bootstrapper = KernelBootstrapper(manifest: WakeyManifest.manifest)
}