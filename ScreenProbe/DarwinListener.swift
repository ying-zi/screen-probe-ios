import Foundation

/// 监听 SpringBoard 的 Darwin 通知（私有 API）来判断锁屏/解锁/屏幕熄灭。
/// 这些通知名不是公开 API，本探针的目的正是验证其在目标 iOS 版本上是否仍有效。
final class DarwinListener {

    // 通知名（新 SDK 要求 CFString 包装成 CFNotificationName）
    private let nLockComplete = CFNotificationName("com.apple.springboard.lockcomplete" as CFString)
    private let nLockState    = CFNotificationName("com.apple.springboard.lockstate" as CFString)
    private let nBlankScreen  = CFNotificationName("com.apple.springboard.hasBlankedScreen" as CFString)

    private var isObserving = false

    /// C 函数回调：Darwin 通知到达时触发
    private let callback: CFNotificationCallback = { _, _, name, _, _ in
        let raw = (name?.rawValue as String?) ?? "(unknown)"
        let kind: String
        switch raw {
        case "com.apple.springboard.lockcomplete": kind = "已锁定"
        case "com.apple.springboard.lockstate":    kind = "锁定状态变化"
        case "com.apple.springboard.hasBlankedScreen": kind = "屏幕熄灭/点亮"
        default: kind = raw
        }
        EventStore.shared.add(name: raw, kind: kind)
    }

    func start() {
        guard !isObserving else { return }
        isObserving = true
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let behavior = CFNotificationSuspensionBehavior.deliverImmediately

        CFNotificationCenterAddObserver(center, nil, callback, nLockComplete, nil, behavior)
        CFNotificationCenterAddObserver(center, nil, callback, nLockState, nil, behavior)
        CFNotificationCenterAddObserver(center, nil, callback, nBlankScreen, nil, behavior)
    }

    func stop() {
        guard isObserving else { return }
        isObserving = false
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        CFNotificationCenterRemoveObserver(center, nil, nLockComplete, nil)
        CFNotificationCenterRemoveObserver(center, nil, nLockState, nil)
        CFNotificationCenterRemoveObserver(center, nil, nBlankScreen, nil)
    }
}
