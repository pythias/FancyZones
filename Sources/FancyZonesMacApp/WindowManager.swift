import ApplicationServices
import Foundation

/// 提供窗口管理接口的占位实现。
/// 后续可接入 AXUIElement 来读取/移动窗口。
final class WindowManager {
    func requestAccessibilityPermission() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    func moveFrontmostWindow(to frame: CGRect) {
        // TODO: 使用 AXUIElementCopyAttributeValue + AXUIElementSetAttributeValue 操作窗口。
        // 目前仅保留接口，便于后续接入。
        _ = frame
    }
}
