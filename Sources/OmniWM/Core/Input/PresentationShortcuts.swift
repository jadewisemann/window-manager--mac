// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import AppKit
import Carbon

/// Shortcuts that only act while Overview is open, resolved from the hotkey bindings and the keyboard layout.
struct PresentationShortcuts: Equatable {
    static let defaults = Self(bindings: HotkeyBindingRegistry.defaults())

    private let overviewMap: [KeyBinding: HotkeyCommand]
    let overviewChords: [KeyBinding]

    init(
        bindings: [HotkeyBinding],
        layout: [UInt16: UInt16] = [:],
        overviewToggleChords: [KeyBinding] = []
    ) {
        let layout = layout.mapValues(KeyboardLayoutKeyCode.lowercased)
        let rows = bindings.compactMap { row -> (HotkeyCommand, [KeyBinding])? in
            guard case .overviewShortcut = row.command else { return nil }
            return (row.command, Self.resolvedChords(for: row, layout: layout))
        }
        var map: [KeyBinding: HotkeyCommand] = [:]
        var ambiguous: Set<KeyBinding> = []
        for (command, chords) in rows {
            for chord in chords {
                if overviewToggleChords.contains(where: chord.conflicts(with:)) { continue }
                if let other = map.updateValue(command, forKey: chord), other != command {
                    ambiguous.insert(chord)
                }
            }
        }
        for chord in ambiguous { map.removeValue(forKey: chord) }
        overviewMap = map
        var overview = Set(map.keys)
        overviewChords = rows.flatMap(\.1).filter { overview.remove($0) != nil }
    }

    func overviewAction(keyCode: UInt16, modifiers: NSEvent.ModifierFlags) -> OverviewShortcut? {
        let chord = Self.eventChord(keyCode: keyCode, modifiers: modifiers)
        guard case let .overviewShortcut(action)? = overviewMap[chord] else { return nil }
        return action
    }

    private static func eventChord(keyCode: UInt16, modifiers: NSEvent.ModifierFlags) -> KeyBinding {
        let mask = ModifierFlagMask.carbonModifiers(independent: UInt64(modifiers.rawValue))
        return KeyBinding(keyCode: UInt32(keyCode), modifiers: mask)
    }
}

extension PresentationShortcuts {
    static func overlappingLocals(
        for trigger: HotkeyTrigger, command: HotkeyCommand, in bindings: [HotkeyBinding],
        layout: [UInt16: UInt16]? = nil
    ) -> [HotkeyBinding] {
        guard let chord = trigger.chordBinding, case .overviewShortcut = command else { return [] }
        let keys = (layout ?? KeyboardLayoutKeyCode.charactersByKeyCode()).mapValues(KeyboardLayoutKeyCode.lowercased)
        return bindings.filter { row in
            guard row.command != command, case .overviewShortcut = row.command else { return false }
            return resolvedChords(for: row, layout: keys).contains(where: chord.conflicts(with:))
        }
    }

    static func isValidLocalTrigger(_ trigger: HotkeyTrigger, for command: HotkeyCommand) -> Bool {
        switch trigger {
        case .presentationDefault,
             .unassigned: return true
        case .mouseButton: return false
        case let .chord(chord):
            guard chord.sidedModifiers.isEmpty, chord.keyCode != UInt32(kVK_Escape) else { return false }
            if chord.modifiers != 0 { return true }
            switch Int(chord.keyCode) {
            case kVK_Tab,
                 kVK_Home,
                 kVK_End,
                 kVK_PageUp,
                 kVK_PageDown,
                 kVK_F1,
                 kVK_F2,
                 kVK_F3,
                 kVK_F4,
                 kVK_F5,
                 kVK_F6,
                 kVK_F7,
                 kVK_F8,
                 kVK_F9,
                 kVK_F10,
                 kVK_F11,
                 kVK_F12,
                 kVK_F13,
                 kVK_F14,
                 kVK_F15,
                 kVK_F16,
                 kVK_F17,
                 kVK_F18,
                 kVK_F19,
                 kVK_F20:
                return true
            default: return false
            }
        }
    }

    private static func resolvedChords(for row: HotkeyBinding, layout: [UInt16: UInt16]) -> [KeyBinding] {
        guard row.binding == .presentationDefault else {
            guard let chord = row.binding.chordBinding, isValidLocalTrigger(row.binding, for: row.command)
            else { return [] }
            return [chord]
        }
        guard let spec = ActionCatalog.spec(for: row.command) else { return [] }
        let primary = spec.defaultBinding
        let fallback = UInt16(primary.keyCode)
        var keyCodes = [fallback]
        if let letter = layoutLetter(for: row.command) {
            keyCodes = letterKeyCodes(letter, fallback: fallback, layout: layout)
        }
        return keyCodes.map { KeyBinding(keyCode: UInt32($0), modifiers: primary.modifiers) }
    }

    private static func layoutLetter(for command: HotkeyCommand) -> Unicode.Scalar? {
        switch command {
        case .overviewShortcut(.closeSelection): "w"
        default: nil
        }
    }

    private static func letterKeyCodes(
        _ letter: Unicode.Scalar, fallback: UInt16, layout: [UInt16: UInt16]
    ) -> [UInt16] {
        let character = KeyboardLayoutKeyCode.letter(letter)
        var matches = layout.keys.filter { layout[$0] == character }.sorted()
        if layout[fallback].map({ $0 > 127 }) ?? true { matches.append(fallback) }
        return matches
    }
}
