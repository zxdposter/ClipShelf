import AppKit
import Carbon

enum ShortcutAction: String, CaseIterable, Identifiable {
    case activate, stack, nextBoard, previousBoard
    case search, newBoard, smartBoard, template, merge, transform, nearby, edit, rename
    var id: Self { self }
    var title: String {
        switch self {
        case .activate: L("启动 ClipShelf")
        case .stack: L("启动或结束顺序粘贴")
        case .nextBoard: L("下一个收藏集")
        case .previousBoard: L("上一个收藏集")
        case .search: L("搜索")
        case .newBoard: L("新建收藏集")
        case .smartBoard: L("新建智能收藏集…")
        case .template: L("粘贴模板")
        case .merge: L("合并粘贴")
        case .transform: L("转换后粘贴…")
        case .nearby: L("查看前后复制记录")
        case .edit: L("编辑")
        case .rename: L("重命名")
        }
    }
    var isGlobal: Bool { self == .activate || self == .stack }
    var eventID: UInt32 { self == .activate ? 1 : 2 }
    var defaultBinding: KeyBinding {
        switch self {
        case .activate: KeyBinding(keyCode: UInt32(kVK_ANSI_V), modifiers: UInt32(cmdKey | shiftKey), key: "V")
        case .stack: KeyBinding(keyCode: UInt32(kVK_ANSI_C), modifiers: UInt32(cmdKey | shiftKey), key: "C")
        case .nextBoard: KeyBinding(keyCode: UInt32(kVK_RightArrow), modifiers: UInt32(cmdKey), key: "→")
        case .previousBoard: KeyBinding(keyCode: UInt32(kVK_LeftArrow), modifiers: UInt32(cmdKey), key: "←")
        case .search: KeyBinding(keyCode: UInt32(kVK_ANSI_F), modifiers: UInt32(cmdKey), key: "F")
        case .newBoard: KeyBinding(keyCode: UInt32(kVK_ANSI_N), modifiers: UInt32(cmdKey | shiftKey), key: "N")
        case .smartBoard: KeyBinding(keyCode: UInt32(kVK_ANSI_N), modifiers: UInt32(cmdKey | optionKey), key: "N")
        case .template: KeyBinding(keyCode: UInt32(kVK_ANSI_T), modifiers: UInt32(cmdKey), key: "T")
        case .merge: KeyBinding(keyCode: UInt32(kVK_ANSI_M), modifiers: UInt32(cmdKey | shiftKey), key: "M")
        case .transform: KeyBinding(keyCode: UInt32(kVK_ANSI_K), modifiers: UInt32(cmdKey), key: "K")
        case .nearby: KeyBinding(keyCode: UInt32(kVK_ANSI_K), modifiers: UInt32(cmdKey | shiftKey), key: "K")
        case .edit: KeyBinding(keyCode: UInt32(kVK_ANSI_E), modifiers: UInt32(cmdKey), key: "E")
        case .rename: KeyBinding(keyCode: UInt32(kVK_ANSI_R), modifiers: UInt32(cmdKey), key: "R")
        }
    }
}

struct KeyBinding: Codable, Equatable {
    let keyCode: UInt32
    let modifiers: UInt32
    let key: String
    var title: String {
        [(UInt32(controlKey), "⌃"), (UInt32(optionKey), "⌥"), (UInt32(shiftKey), "⇧"), (UInt32(cmdKey), "⌘")]
            .filter { modifiers & $0.0 != 0 }.map(\.1).joined() + key
    }
    static func carbonModifiers(_ flags: NSEvent.ModifierFlags) -> UInt32 {
        var result: UInt32 = 0
        if flags.contains(.command) { result |= UInt32(cmdKey) }
        if flags.contains(.shift) { result |= UInt32(shiftKey) }
        if flags.contains(.option) { result |= UInt32(optionKey) }
        if flags.contains(.control) { result |= UInt32(controlKey) }
        return result
    }
    func matches(_ event: NSEvent) -> Bool { keyCode == event.keyCode && modifiers == Self.carbonModifiers(event.modifierFlags) }
    func sameKeys(as other: KeyBinding) -> Bool { keyCode == other.keyCode && modifiers == other.modifiers }
    var reservedOnShelf: Bool {
        let code = Int(keyCode)
        if [kVK_Escape, kVK_Return, kVK_ANSI_KeypadEnter, kVK_Tab, kVK_Space].contains(code) { return true }
        if [kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5, kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9].contains(code) { return true }
        return modifiers == UInt32(cmdKey) && [kVK_ANSI_A, kVK_ANSI_C, kVK_ANSI_X, kVK_ANSI_V, kVK_ANSI_Z, kVK_ANSI_Q, kVK_ANSI_W, kVK_ANSI_Comma].contains(code)
    }
    var validGlobal: Bool { modifiers & UInt32(cmdKey | optionKey | controlKey) != 0 }
    static func from(_ event: NSEvent) -> KeyBinding {
        let names: [UInt16: String] = [UInt16(kVK_LeftArrow): "←", UInt16(kVK_RightArrow): "→", UInt16(kVK_UpArrow): "↑", UInt16(kVK_DownArrow): "↓", UInt16(kVK_Return): "↩", UInt16(kVK_Space): "Space", UInt16(kVK_Tab): "⇥", UInt16(kVK_Delete): "⌫"]
        return KeyBinding(keyCode: UInt32(event.keyCode), modifiers: carbonModifiers(event.modifierFlags), key: names[event.keyCode] ?? event.charactersIgnoringModifiers?.uppercased() ?? "Key \(event.keyCode)")
    }
}

enum KeyModifier: String, CaseIterable, Identifiable {
    case command, option, control, shift
    var id: Self { self }
    var title: String {
        switch self { case .command: "⌘ Command"; case .option: "⌥ Option"; case .control: "⌃ Control"; case .shift: "⇧ Shift" }
    }
    var flag: NSEvent.ModifierFlags {
        switch self { case .command: .command; case .option: .option; case .control: .control; case .shift: .shift }
    }
}
