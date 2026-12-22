import Carbon.HIToolbox
import QuadrantCore

/// The one global hotkey, registered exclusively, so a combination another app holds is refused (AD-31).
@MainActor final class HotkeyCenter {
    private var reference: EventHotKeyRef?
    private var handler: EventHandlerRef?
    private let seams: Seams
    private let onPress: () -> Void

    init(seams: Seams, onPress: @escaping () -> Void) {
        self.seams = seams
        self.onPress = onPress
    }

    private func install() {
        guard handler == nil else { return }
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, context in
            guard let context else { return noErr }
            let center = Unmanaged<HotkeyCenter>.fromOpaque(context).takeUnretainedValue()
            MainActor.assumeIsolated { center.onPress() }
            return noErr
        }, 1, &type, Unmanaged.passUnretained(self).toOpaque(), &handler)
    }

    /// `taken` or `taken:control+option+command+k`: another app holds every combination, or that one.
    private func isTakenInTest(_ hotkey: Hotkey) -> Bool {
        guard let plan = seams.value("QUADRANT_HOTKEY_FIXTURE"), plan.hasPrefix("taken") else { return false }
        guard plan.count > 6 else { return true }
        return plan.dropFirst(6).lowercased() == (hotkey.modifiers + [hotkey.key.lowercased()]).joined(separator: "+")
    }

    func register(_ hotkey: Hotkey) -> Bool {
        release()
        guard !isTakenInTest(hotkey) else { return false }
        install()
        let flags = ["control": controlKey, "option": optionKey, "shift": shiftKey, "command": cmdKey]
        let modifiers = hotkey.modifiers.reduce(0) { $0 | (flags[$1] ?? 0) }
        let id = EventHotKeyID(signature: 0x5155_4144, id: 1)
        let status = RegisterEventHotKey(UInt32(hotkey.keyCode), UInt32(modifiers), id, GetApplicationEventTarget(), OptionBits(kEventHotKeyExclusive), &reference)
        return status == noErr
    }

    func release() {
        if let reference { UnregisterEventHotKey(reference) }
        reference = nil
    }
}
