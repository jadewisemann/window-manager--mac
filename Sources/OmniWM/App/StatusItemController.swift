// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import AppKit

/// Minimal menu bar item: open the settings file, show settings errors, quit.
@MainActor
final class StatusItemController: NSObject, NSMenuDelegate {
    private let settings: SettingsStore
    private var statusItem: NSStatusItem?
    private var modeLabel: String?

    init(settings: SettingsStore) {
        self.settings = settings
        super.init()
    }

    func applyVisibility() {
        if settings.statusBar.enabled {
            install()
        } else {
            cleanup()
        }
    }

    func cleanup() {
        guard let statusItem else { return }
        NSStatusBar.system.removeStatusItem(statusItem)
        self.statusItem = nil
    }

    private func install() {
        guard statusItem == nil else { return }
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = OmniWMBrandMark.statusItemImage(pointSize: NSStatusBar.system.thickness)
        item.button?.imagePosition = .imageLeading
        item.button?.toolTip = "OmniWM"
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        statusItem = item
        applyModeLabel()
    }

    /// Names the active keyboard mode next to the icon, so prefix and paused modes stay visible.
    func showKeyboardMode(_ kind: KeyboardModeKind, name: String?) {
        modeLabel = switch kind {
        case .normal: nil
        case .paused: "Paused"
        case .prefix: "Prefix"
        case .window: "Window"
        case .named: name ?? "Mode"
        }
        applyModeLabel()
    }

    private func applyModeLabel() {
        statusItem?.button?.title = modeLabel.map { " " + $0 } ?? ""
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if let reason = noticeReason {
            let notice = NSMenuItem(title: "Settings error: \(reason)", action: nil, keyEquivalent: "")
            notice.isEnabled = false
            menu.addItem(notice)
            menu.addItem(.separator())
        }
        menu.addItem(item("Open Settings File", #selector(openSettingsFile), key: ","))
        menu.addItem(item("Reveal Settings Folder", #selector(revealSettingsFolder)))
        menu.addItem(.separator())
        menu.addItem(item("Quit OmniWM", #selector(quit), key: "q"))
    }

    private var noticeReason: String? {
        switch settings.configNotice {
        case let .persistenceWriteBlocked(reason),
             let .invalidRejected(reason),
             let .tomlImportFailed(reason): reason
        case nil: nil
        }
    }

    private func item(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    @objc func openSettingsFile() {
        NSWorkspace.shared.open(settings.settingsFileURL)
    }

    @objc private func revealSettingsFolder() {
        NSWorkspace.shared.activateFileViewerSelecting([settings.settingsFileURL])
    }

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
}
