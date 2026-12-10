// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

extension SettingsStore {
    func toExport() -> SettingsExport {
        var export = SettingsExport(
            hotkeysEnabled: hotkeysEnabled,
            focus: focus.export(),
            mouseWarp: pointer.export(),
            routing: monitors.export(),
            monitorRanking: monitors.ranking,
            gaps: gaps.export(),
            niri: niri.export(),
            workspaceConfigurations: workspaces.configurations,
            defaultLayoutType: workspaces.defaultLayoutType,
            borders: borders.export(),
            overview: overview.export(),
            keyboardModes: keyboardModes.export(),
            hotkeyBindings: hotkeyBindings,
            systemHyperTrigger: systemHyperTrigger,
            hyperKeyModifiers: hyperKeyModifiers,
            scratchpads: SettingsExport.Scratchpads(labels: scratchpadLabels),
            appRules: appRules,
            monitorOrientationSettings: monitors.orientationOverrides,
            monitorNiriSettings: niri.monitorOverrides,
            dwindle: dwindle.export(),
            monitorDwindleSettings: dwindle.monitorOverrides,
            monitorGapSettings: gaps.monitorOverrides.filter(\.hasOverrides),
            ipcEnabled: ipcEnabled,
            gestures: gestures.export(),
            statusBar: statusBar.export(),
            animationsEnabled: animationsEnabled,
            animationSpeed: animationSpeed,
            slideWorkspaceSwitches: slideWorkspaceSwitches
        )
        workspaces.exportBehavior(into: &export)
        exportAppearance(into: &export)
        return export
    }

    private func exportAppearance(into export: inout SettingsExport) {
        export.tabRailAppIcons = tabRailAppIcons
        export.tabRailMode = tabRailMode
    }

    func applyServiceSettings(_ export: SettingsExport) {
        ipcEnabled = export.ipcEnabled
        gestures.apply(export.gestures)
        statusBar.apply(export.statusBar)
        animationsEnabled = export.animationsEnabled
        animationSpeed = export.animationSpeed
        slideWorkspaceSwitches = export.slideWorkspaceSwitches

        tabRailAppIcons = export.tabRailAppIcons
        tabRailMode = export.tabRailMode
    }
}
