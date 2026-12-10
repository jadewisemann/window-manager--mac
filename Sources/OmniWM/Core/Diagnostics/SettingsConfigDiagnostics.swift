// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation

enum SettingsConfigDiagnostics {
    static func issues(
        directoryURL: URL = SettingsFilePersistence.defaultDirectoryURL,
        notice: SettingsConfigNotice? = nil,
        tomlImport: TOMLImportNotice? = nil
    ) -> [DiagnosticsIssue] {
        var issues: [DiagnosticsIssue] = []
        if let tomlImport {
            issues.append(DiagnosticsIssue(kind: .tomlImported(tomlImport), configFileURL: tomlImport.file))
        }
        if let notice {
            let kind: DiagnosticsIssue.Kind = switch notice {
            case let .persistenceWriteBlocked(reason): .settingsPersistenceBlocked(reason: reason)
            case let .invalidRejected(reason): .settingsInvalidRejected(reason: reason)
            case let .tomlImportFailed(reason): .settingsTOMLImportFailed(reason: reason)
            }
            let file = if case .tomlImportFailed = notice { "settings.toml" } else { SettingsFilePersistence.fileName }
            issues.append(DiagnosticsIssue(kind: kind, configFileURL: directoryURL.appendingPathComponent(file)))
        }
        return issues
    }
}
