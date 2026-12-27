// 全局热键 option+return → kitty（仅 macOS）
// - kitty 在前台：在当前窗口横向分屏
// - 其他 app 在前台：打开 / 聚焦 kitty
// 编译：swiftc -O kitty-hotkey.swift -o kitty-hotkey

import AppKit
import Carbon.HIToolbox

private let kittyBundleID = "net.kovidgoyal.kitty"
private let kittyPath = "/Applications/kitty.app/Contents/MacOS/kitty"
private let logPath = NSHomeDirectory() + "/Library/Logs/kitty-hotkey.log"
private let hotKeySignature: OSType = 0x4B545459 // 'KTTY'
private let hotKeyIDValue: UInt32 = 1

private var hotKeyRef: EventHotKeyRef?
private var eventHandlerRef: EventHandlerRef?

private func log(_ message: String) {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let line = "\(formatter.string(from: Date())) \(message)\n"
    let url = URL(fileURLWithPath: logPath)
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    if let handle = try? FileHandle(forWritingTo: url) {
        handle.seekToEndOfFile()
        handle.write(Data(line.utf8))
        try? handle.close()
    } else {
        try? line.write(to: url, atomically: true, encoding: .utf8)
    }
}

/// kitty 在前台时在当前窗口横向分屏；成功返回 true。
private func splitKitty() -> Bool {
    for app in NSRunningApplication.runningApplications(withBundleIdentifier: kittyBundleID) where !app.isTerminated {
        // kitty 的 listen_on 会自动生成 /tmp/mykitty-<pid>
        let socket = "/tmp/mykitty-\(app.processIdentifier)"
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: socket, isDirectory: &isDirectory), !isDirectory.boolValue else { continue }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: kittyPath)
        process.arguments = ["@", "--to", "unix:\(socket)", "launch", "--bias=50", "--location=hsplit", "--cwd=current"]
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            process.waitUntilExit()
            if process.terminationStatus == 0 { return true }
        } catch {
            log("split error: \(error)")
        }
    }
    return false
}

/// 通过 LaunchServices 打开/激活 kitty（等价 open -a kitty，无子进程开销）。
private func activateOrOpenKitty(completion: @escaping () -> Void) {
    let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: kittyBundleID)
        ?? URL(fileURLWithPath: "/Applications/kitty.app")
    let configuration = NSWorkspace.OpenConfiguration()
    configuration.activates = true
    NSWorkspace.shared.openApplication(at: appURL, configuration: configuration) { _, error in
        if let error { log("openApplication error: \(error)") }
        completion()
    }
}

private func performAction(completion: @escaping () -> Void) {
    let started = Date()
    let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "nil"
    if front == kittyBundleID {
        let ok = splitKitty()
        log("trigger front=\(front) split=\(ok) \(elapsedMs(since: started))ms")
        completion()
    } else {
        activateOrOpenKitty {
            log("trigger front=\(front) open \(elapsedMs(since: started))ms")
            completion()
        }
    }
}

private func elapsedMs(since start: Date) -> Int {
    Int(Date().timeIntervalSince(start) * 1000)
}

private func installHotKey() -> Bool {
    var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    let installStatus = InstallEventHandler(GetApplicationEventTarget(), { _, event, _ -> OSStatus in
        var eventHotKeyID = EventHotKeyID()
        let status = GetEventParameter(
            event,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &eventHotKeyID
        )
        if status == noErr, eventHotKeyID.signature == hotKeySignature, eventHotKeyID.id == hotKeyIDValue {
            DispatchQueue.global(qos: .userInteractive).async { performAction(completion: {}) }
        }
        return noErr
    }, 1, &eventType, nil, &eventHandlerRef)
    guard installStatus == noErr else {
        log("InstallEventHandler failed: \(installStatus)")
        return false
    }

    let hotKeyID = EventHotKeyID(signature: hotKeySignature, id: hotKeyIDValue)
    let registerStatus = RegisterEventHotKey(
        UInt32(kVK_Return),
        UInt32(optionKey),
        hotKeyID,
        GetApplicationEventTarget(),
        0,
        &hotKeyRef
    )
    guard registerStatus == noErr else {
        log("RegisterEventHotKey failed: \(registerStatus)")
        return false
    }
    return true
}

// `--once`：执行一次动作后退出，方便测试与测延迟
if CommandLine.arguments.contains("--once") {
    let semaphore = DispatchSemaphore(value: 0)
    DispatchQueue.global(qos: .userInteractive).async { performAction { semaphore.signal() } }
    _ = semaphore.wait(timeout: .now() + 5)
    exit(0)
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
if installHotKey() {
    log("started: option+return registered")
} else {
    log("startup failed")
    exit(1)
}
app.run()
