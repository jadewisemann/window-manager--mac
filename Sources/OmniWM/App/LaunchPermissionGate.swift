// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import AppKit
import ApplicationServices

/// Blocks startup until Accessibility and Input Monitoring are granted.
/// Screen Recording is optional (Overview thumbnails) and is requested once.
@MainActor
enum LaunchPermissionGate {
    static func run(runtimeState: RuntimeStateStore, onReady: @escaping @MainActor () -> Void) {
        requestScreenRecordingOnce(runtimeState: runtimeState)
        while !requiredGranted() {
            requestRequired()
            guard presentMissingPermissionsAlert() else {
                NSApplication.shared.terminate(nil)
                return
            }
        }
        onReady()
    }

    private static func requiredGranted() -> Bool {
        AXIsProcessTrusted() && HotkeyCenter.inputMonitoringAccessGranted()
    }

    private static func requestRequired() {
        if !AXIsProcessTrusted() {
            let options: NSDictionary = [axTrustedCheckOptionPrompt as NSString: true]
            _ = AXIsProcessTrustedWithOptions(options)
        }
        if !HotkeyCenter.inputMonitoringAccessGranted() {
            _ = HotkeyCenter.requestInputMonitoringAccess()
        }
    }

    private static func requestScreenRecordingOnce(runtimeState: RuntimeStateStore) {
        guard !ScreenCapturePermissionMonitor.shared.refresh(),
              !runtimeState.screenRecordingPromptDeclined
        else { return }
        _ = CGRequestScreenCaptureAccess()
        runtimeState.screenRecordingPromptDeclined = true
    }

    /// Returns false when the user chooses to quit.
    private static func presentMissingPermissionsAlert() -> Bool {
        var missing: [String] = []
        if !AXIsProcessTrusted() { missing.append("• Accessibility") }
        if !HotkeyCenter.inputMonitoringAccessGranted() { missing.append("• Input Monitoring") }
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "OmniWM Needs Permission"
        alert.informativeText = """
        Allow OmniWM in System Settings → Privacy & Security, then click Check Again:

        \(missing.joined(separator: "\n"))
        """
        alert.addButton(withTitle: "Check Again")
        alert.addButton(withTitle: "Quit OmniWM")
        alert.buttons.last?.keyEquivalent = "\u{1b}"
        NSApplication.shared.activate(ignoringOtherApps: true)
        return alert.runModal() == .alertFirstButtonReturn
    }
}
