// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation
import OmniWMIPC

extension WMController {
    var hasWindowOrLayoutEventSubscribers: Bool {
        ipcApplicationBridge?.hasSubscribers(for: .windowsChanged) == true
            || ipcApplicationBridge?.hasSubscribers(for: .layoutChanged) == true
    }

    var hasNiriColumnSummaryConsumers: Bool {
        hasWindowOrLayoutEventSubscribers
    }

    func requestWorkspaceBarRefresh() {
        surfaceReconciler.noteWorldChanged()
    }

    func publishWorkspaceDataChanges(from previous: DesiredSurfaceScene, to desired: DesiredSurfaceScene) {
        publishWorkspaceDataChanges(Self.workspaceDataChannels(from: previous, to: desired))
    }

    func publishWindowDigestChanges(from previous: WorkspaceWindowDigest, to desired: WorkspaceWindowDigest) {
        guard desired != previous else { return }
        publishWorkspaceDataChanges(Self.windowDigestChannels)
    }

    private static let windowDigestChannels: [IPCSubscriptionChannel] = [.windowsChanged, .layoutChanged]

    private func publishWorkspaceDataChanges(_ channels: consuming [IPCSubscriptionChannel]) {
        guard !channels.isEmpty, let ipcApplicationBridge else { return }
        Task { [channels = consume channels] in
            for channel in channels {
                await ipcApplicationBridge.publishEvent(channel)
            }
        }
    }

    static func workspaceDataChannels(
        from previous: DesiredSurfaceScene,
        to desired: DesiredSurfaceScene
    ) -> [IPCSubscriptionChannel] {
        if desired.windowDigest != previous.windowDigest {
            return windowDigestChannels
        }
        return niriColumnDataChannels(from: previous.niriColumns, to: desired.niriColumns)
    }

    private static func niriColumnDataChannels(
        from previousColumns: borrowing [WorkspaceDescriptor.ID: NiriColumnSummary],
        to desiredColumns: borrowing [WorkspaceDescriptor.ID: NiriColumnSummary]
    ) -> [IPCSubscriptionChannel] {
        guard desiredColumns != previousColumns else { return [] }
        var channels: [IPCSubscriptionChannel] = []
        if desiredColumns.mapValues(\.columnIndexByToken) != previousColumns.mapValues(\.columnIndexByToken) {
            channels.append(.windowsChanged)
        }
        if desiredColumns.mapValues(\.viewport) != previousColumns.mapValues(\.viewport)
            || desiredColumns.mapValues(\.displayModes) != previousColumns.mapValues(\.displayModes)
        {
            channels.append(.layoutChanged)
        }
        return channels
    }
}
