// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation

/// The window facts `windows-changed` subscribers can observe, minus frames, so animation ticks
/// do not count as window changes. Reconciles compare digests to decide when to publish.
struct WorkspaceWindowDigest: Equatable {
    struct Window: Equatable {
        let token: WindowToken
        let title: String
        let mode: TrackedWindowMode
        let isFocused: Bool
        let isAppHidden: Bool
        let isScratchpad: Bool
    }

    struct Workspace: Equatable {
        let id: WorkspaceDescriptor.ID
        let name: String
        let isActive: Bool
        let windows: [Window]
    }

    var workspaces: [Workspace] = []
}
