// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation

/// Settings this build no longer reads. Files written by earlier builds still carry them, so
/// decoding skips them instead of rejecting the whole file as holding an unknown setting.
enum SettingsRetiredKeys {
    private static let paths: Set<[String]> = [
        ["appTheming"],
        ["clipboard"],
        ["commandPalette"],
        ["hiddenBar"],
        ["island"],
        ["launcher"],
        ["monitorBarOverrides"],
        ["quakeTerminal"],
        ["shellPermissions"],
        ["statusMenu"],
        ["windowSwitcher"],
        ["workspaceBar"],
        ["general", "pausePalettePasteDuringSecureInput"],
        ["general", "preventSleepEnabled"],
        ["general", "showSecureInputExplanation"],
        ["general", "updateChecksEnabled"],
    ]

    static func contains(_ path: [String]) -> Bool {
        paths.contains(path)
    }

    private static let actionIDs: Set<String> = [
        "mediaNext", "mediaPlayPause", "mediaPrevious", "volumeDown", "volumeMute", "volumeUp",
        "openCommandPalette", "openCommunity", "openMenuAnywhere", "openSettings", "openWelcome",
        "renameWorkspace", "toggleHiddenBarPanel", "toggleQuakeTerminal", "toggleSystemStats",
        "toggleWorkspaceBarVisibility",
    ]

    private static let actionIDPrefixes = [
        "newShellAppWindow.", "openCommandPalette.", "openShellApp.", "palette.", "toggleShellWidget.",
        "windowSwitcher.",
    ]

    /// Hotkey rows for removed actions, which saved files from earlier builds still list.
    static func containsActionID(_ id: String) -> Bool {
        actionIDs.contains(id) || actionIDPrefixes.contains { id.hasPrefix($0) }
    }
}
