// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import AppKit
import OmniWM

@main
@MainActor
enum OmniWMApp {
    static func main() {
        FormattingLocale.pinEnglish()
        let bootstrap = AppBootstrapState()
        AppDelegate.sharedBootstrap = bootstrap
        let delegate = AppDelegate()
        let application = NSApplication.shared
        application.delegate = delegate
        withExtendedLifetime((bootstrap, delegate)) {
            application.run()
        }
    }
}
