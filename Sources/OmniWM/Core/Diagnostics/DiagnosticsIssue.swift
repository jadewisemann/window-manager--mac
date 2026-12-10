// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import CoreGraphics
import Foundation

enum DiagnosticsIssueSeverity: Equatable {
    case warning
    case critical
}

enum DockEdge: String, Equatable {
    case left
    case right
    case bottom

    var displayName: String {
        switch self {
        case .left: "Left"
        case .right: "Right"
        case .bottom: "Bottom"
        }
    }

    var localizedName: String {
        switch self {
        case .left:
            "left"
        case .right:
            "right"
        case .bottom:
            "bottom"
        }
    }
}

struct DiagnosticsIssue: Identifiable, Equatable {
    enum Kind: Equatable {
        case accessibilityNotGranted
        case hotkeyRegistration(command: String, reason: HotkeyRegistrationFailureReason)
        case hotkeySidedHyper(actionID: String, command: String, chord: String, side: String)
        case fixedDock(monitorName: String, edge: DockEdge, inset: CGFloat, displayId: CGDirectDisplayID)
        case horizontalDisplayArrangement(
            firstName: String,
            secondName: String,
            firstDisplayId: CGDirectDisplayID,
            secondDisplayId: CGDirectDisplayID
        )
        case settingsPersistenceBlocked(reason: String)
        case settingsInvalidRejected(reason: String)
        case settingsTOMLImportFailed(reason: String)
        case tomlImported(TOMLImportNotice)
    }

    let kind: Kind
    let configFileURL: URL?

    init(kind: Kind, configFileURL: URL? = nil) {
        self.kind = kind
        self.configFileURL = configFileURL
    }

    var opensConfigFileDirectly: Bool {
        switch kind {
        case .settingsTOMLImportFailed,
             .tomlImported: true
        default: false
        }
    }

    var id: String {
        switch kind {
        case .accessibilityNotGranted: "accessibility"
        case let .hotkeyRegistration(command, _): "hotkey:\(command)"
        case let .hotkeySidedHyper(actionID, _, _, _): "hotkey-sided-hyper:\(actionID)"
        case let .fixedDock(_, edge, _, displayId): "fixedDock:\(displayId):\(edge.rawValue)"
        case let .horizontalDisplayArrangement(_, _, first, second): "displayArrangement:\(first):\(second)"
        case .settingsPersistenceBlocked: "settings-persistence-blocked"
        case .settingsInvalidRejected: "settings-invalid-rejected"
        case .settingsTOMLImportFailed: "settings-toml-import-failed"
        case .tomlImported: "toml-imported"
        }
    }

    var severity: DiagnosticsIssueSeverity {
        switch kind {
        case .accessibilityNotGranted,
             .settingsPersistenceBlocked,
             .settingsTOMLImportFailed:
            .critical
        case .hotkeyRegistration,
             .hotkeySidedHyper,
             .fixedDock,
             .horizontalDisplayArrangement,
             .settingsInvalidRejected,
             .tomlImported:
            .warning
        }
    }

    var title: String {
        switch kind {
        case .accessibilityNotGranted: "Accessibility access required"
        case let .hotkeyRegistration(command, _): "Hotkey unavailable: \(command)"
        case let .hotkeySidedHyper(_, command, _, _): "Hyper shortcut may not fire: \(command)"
        case let .fixedDock(monitorName, _, _, _): "Fixed Dock detected on \(monitorName)"
        case .horizontalDisplayArrangement: "Unsupported vertical display overlap detected"
        case .settingsPersistenceBlocked: "Settings writes blocked"
        case .settingsInvalidRejected: "Invalid settings left untouched"
        case .settingsTOMLImportFailed: "settings.toml couldn't be converted"
        case .tomlImported: "TOML settings converted to Luau"
        }
    }

    var message: String {
        switch kind {
        case .accessibilityNotGranted:
            "OmniWM needs Accessibility access to observe and manage windows."
        case let .hotkeyRegistration(_, reason):
            switch reason {
            case .duplicateBinding: "Two OmniWM commands are bound to this shortcut."
            case .systemReserved: "macOS or another app already uses this shortcut."
            case .requiresInputMonitoring: "This shortcut needs Input Monitoring permission."
            }
        case let .hotkeySidedHyper(_, command, chord, side):
            "\(command) is restricted to \(side)-side modifiers (\(chord)). The Hyper key sends generic modifiers, "
                + "not specific left/right keys, so this shortcut won't trigger from Hyper "
                + "(only from physically holding all four \(side) modifier keys at once)."
        case let .fixedDock(_, edge, inset, _):
            "The Dock appears to reserve \(Int(inset.rounded())) px on the \(edge.displayName.lowercased()) edge. "
                + "Parked windows can be clamped to the Dock boundary and leave a visible strip."
        case let .horizontalDisplayArrangement(firstName, secondName, _, _):
            "\(firstName) and \(secondName) overlap vertically in the display arrangement. "
                + "Horizontally parked windows can bleed onto the neighboring display."
        case let .settingsPersistenceBlocked(reason):
            "OmniWM left \(configPath) untouched and blocked configuration writes: \(reason)"
        case let .settingsInvalidRejected(reason):
            "OmniWM could not decode \(configPath) and left the file untouched: \(reason) The active settings were not changed."
        case let .settingsTOMLImportFailed(reason):
            "OmniWM couldn't convert \(configPath) to settings.luau: \(reason) It is using default settings and saves no changes until the conversion succeeds."
        case let .tomlImported(notice):
            notice.message
        }
    }

    var remediation: String {
        switch kind {
        case .accessibilityNotGranted:
            "Open System Settings → Privacy & Security → Accessibility and enable OmniWM."
        case let .hotkeyRegistration(_, reason):
            switch reason {
            case .duplicateBinding: "Assign a unique chord to one of the commands in Hotkeys."
            case .systemReserved: "Reassign this command to a free chord in Hotkeys."
            case .requiresInputMonitoring: "Grant Input Monitoring in System Settings, or reassign the chord."
            }
        case .hotkeySidedHyper:
            "In Hotkeys, set this shortcut's modifier side to “Either”, or re-record it without a side restriction. "
                + "A single Hyper key emits generic modifier flags, so a left- or right-restricted binding cannot match it."
        case .fixedDock:
            "Enable Dock auto-hide in System Settings → Desktop & Dock, or move the Dock off the parking edge."
        case .horizontalDisplayArrangement:
            "Arrange displays vertically or diagonally in System Settings → Displays so frames do not overlap."
        case .settingsPersistenceBlocked:
            "Resolve the reported file problem at \(configPath), then reload or restart OmniWM."
        case .settingsInvalidRejected:
            "Correct the reported value in \(configPath) and save the file to apply your settings."
        case .tomlImported:
            "Check the converted files. The TOML files stay where they were."
        case .settingsTOMLImportFailed:
            "Fix \(configPath), or remove it to start from defaults, then relaunch OmniWM."
        }
    }

    var systemSettingsURLString: String? {
        switch kind {
        case .accessibilityNotGranted:
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        case .fixedDock:
            "x-apple.systempreferences:com.apple.preference.dock"
        case .horizontalDisplayArrangement:
            "x-apple.systempreferences:com.apple.preference.displays"
        case .hotkeyRegistration:
            "x-apple.systempreferences:com.apple.preference.keyboard"
        case .hotkeySidedHyper,
             .settingsPersistenceBlocked,
             .settingsInvalidRejected,
             .settingsTOMLImportFailed,
             .tomlImported:
            nil
        }
    }

    var revealsConfigFolder: Bool {
        switch kind {
        case .settingsPersistenceBlocked,
             .settingsInvalidRejected,
             .settingsTOMLImportFailed,
             .tomlImported:
            true
        default:
            false
        }
    }

    private var configPath: String {
        (configFileURL ?? SettingsFilePersistence.fileURL).path
    }

    var localizedTitle: String {
        switch kind {
        case .accessibilityNotGranted: "Accessibility access required"
        case let .hotkeyRegistration(command, _):
            "Hotkey unavailable: \(localizedCommand(command))"
        case let .hotkeySidedHyper(actionID, command, _, _):
            "Hyper shortcut may not fire: \(localizedCommand(command, actionID: actionID))"
        case let .fixedDock(monitorName, _, _, _):
            "Fixed Dock detected on \(monitorName)"
        case .horizontalDisplayArrangement:
            "Unsupported vertical display overlap detected"
        case .settingsPersistenceBlocked: "Settings writes blocked"
        case .settingsInvalidRejected: "Invalid settings left untouched"
        case .settingsTOMLImportFailed: "settings.toml couldn't be converted"
        case .tomlImported: "TOML settings converted to Luau"
        }
    }

    var localizedMessage: String {
        switch kind {
        case .accessibilityNotGranted:
            return "OmniWM needs Accessibility access to observe and manage windows."
        case let .hotkeyRegistration(_, reason):
            switch reason {
            case .duplicateBinding:
                return "Two OmniWM commands are bound to this shortcut."
            case .systemReserved:
                return "macOS or another app already uses this shortcut."
            case .requiresInputMonitoring:
                return "This shortcut needs Input Monitoring permission."
            }
        case let .hotkeySidedHyper(actionID, command, chord, side):
            let localizedSide = side == "Left"
                ? "left"
                : "right"
            return "\(localizedCommand(command, actionID: actionID)) is restricted to \(localizedSide)-side modifiers (\(chord)). The Hyper key sends generic modifiers, not specific left/right keys, so this shortcut won't trigger from Hyper (only from physically holding all four \(localizedSide) modifier keys at once)."
        case let .fixedDock(_, edge, inset, _):
            return "The Dock appears to reserve \(Int(inset.rounded())) px on the \(edge.localizedName) edge. Parked windows can be clamped to the Dock boundary and leave a visible strip."
        case let .horizontalDisplayArrangement(firstName, secondName, _, _):
            return "\(firstName) and \(secondName) overlap vertically in the display arrangement. Horizontally parked windows can bleed onto the neighboring display."
        case let .settingsPersistenceBlocked(reason):
            return "OmniWM left \(configPath) untouched and blocked configuration writes: \(reason)"
        case let .settingsInvalidRejected(reason):
            return "OmniWM could not decode \(configPath) and left the file untouched: \(reason) The active settings were not changed."
        case let .settingsTOMLImportFailed(reason):
            return "OmniWM couldn't convert \(configPath) to settings.luau: \(reason) It is using default settings and saves no changes until the conversion succeeds."
        case let .tomlImported(notice):
            return notice.message
        }
    }

    private func localizedCommand(_ title: String, actionID: String? = nil) -> String {
        if let actionID, let specTitle = ActionCatalog.spec(for: actionID)?.title {
            return specTitle
        }
        return title
    }
}

extension DiagnosticsIssue {
    var localizedRemediation: String {
        switch kind {
        case .accessibilityNotGranted:
            "Open System Settings → Privacy & Security → Accessibility and enable OmniWM."
        case let .hotkeyRegistration(_, reason):
            switch reason {
            case .duplicateBinding:
                "Assign a unique chord to one of the commands in Hotkeys."
            case .systemReserved:
                "Reassign this command to a free chord in Hotkeys."
            case .requiresInputMonitoring:
                "Grant Input Monitoring in System Settings, or reassign the chord."
            }
        case .hotkeySidedHyper:
            "In Hotkeys, set this shortcut's modifier side to “Either”, or re-record it without a side restriction. A single Hyper key emits generic modifier flags, so a left- or right-restricted binding cannot match it."
        case .fixedDock:
            "Enable Dock auto-hide in System Settings → Desktop & Dock, or move the Dock off the parking edge."
        case .horizontalDisplayArrangement:
            "Arrange displays vertically or diagonally in System Settings → Displays so frames do not overlap."
        case .settingsPersistenceBlocked:
            "Resolve the reported file problem at \(configPath), then reload or restart OmniWM."
        case .settingsInvalidRejected:
            "Correct the reported value in \(configPath) and save the file to apply your settings."
        case .tomlImported:
            "Check the converted files. The TOML files stay where they were."
        case .settingsTOMLImportFailed:
            "Fix \(configPath), or remove it to start from defaults, then relaunch OmniWM."
        }
    }
}
