// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import OmniWMAutomation
import OmniWMIPC

extension WMController {
    func performKeyboardModeCommand(_ command: IPCKeyboardModeCommand) -> ExternalCommandResult {
        hotkeys.performKeyboardModeCommand(command) ? .executed : .noChange
    }

    func updateKeyboardModeSettings() {
        hotkeys.configureKeyboardModes(settings.keyboardModes.export())
    }

    func keyboardModeDidChange(_ kind: KeyboardModeKind) {
        if keyboardModeKind != kind {
            keyboardModeKind = kind
            surfaceReconciler.noteBordersAndBarsChanged()
        }
        refreshKeyboardModeIndicator()
    }

    func refreshKeyboardModeIndicator() {
        statusItemController?.showKeyboardMode(keyboardModeKind, name: hotkeys.activeNamedKeyMode?.name)
    }
}
