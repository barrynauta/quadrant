// Drives an app through the accessibility interface, for the smoke test and the UI checks.
// Usage: ax <pid> <command> [arguments] [-- <command> ...]
//   dump [text]            the element tree (only lines that hold the text)
//   open                   presses the menu bar item
//   show                   opens the popover when no surface shows
//   wait <text> [seconds]  waits until an element with the text in its name, value or id shows; prints the milliseconds
//   gone <text> [seconds]  waits until no such element shows
//   press <text> [n]       presses the n-th match (0 is the first)
//   set <text> <value>     sets the value of a field and focuses it
//   menu <text> <item>...  opens the context menu (or the pop-up) of an element and picks the items
//   key <code> [modifiers] a key press, sent to the app only
//   hotkey <code> [modifiers] a key press for the whole session (a global hotkey)
//   type <text>            types characters, sent to the app only
//   shot <file.png>        a picture of the front window of the app
//   sleep <seconds>
import AppKit
import ApplicationServices

var args = Array(CommandLine.arguments.dropFirst())
guard AXIsProcessTrusted() else { print("ax: no accessibility permission for this terminal"); exit(3) }
guard let pid = args.first.flatMap({ Int32($0) }) else { print("ax: usage: ax <pid> <command>"); exit(2) }
args.removeFirst()
let app = AXUIElementCreateApplication(pid)
AXUIElementSetMessagingTimeout(app, 5)

func value(_ e: AXUIElement, _ name: String) -> AnyObject? {
    var v: AnyObject?
    return AXUIElementCopyAttributeValue(e, name as CFString, &v) == .success ? v : nil
}
func text(_ e: AXUIElement, _ name: String) -> String {
    guard let v = value(e, name) else { return "" }
    return (v as? String) ?? (v as? NSNumber)?.stringValue ?? ""
}
func children(_ e: AXUIElement) -> [AXUIElement] { value(e, "AXChildren") as? [AXUIElement] ?? [] }
func roots() -> [AXUIElement] {
    var list = value(app, "AXWindows") as? [AXUIElement] ?? []
    if let bar = value(app, "AXExtrasMenuBar") { list.append(bar as! AXUIElement) }
    // never the main menu bar: its Apple menu lists the user's recent files
    for c in children(app) where text(c, "AXRole") != "AXMenuBar" && !list.contains(where: { CFEqual($0, c) }) { list.append(c) }
    return list
}
func line(_ e: AXUIElement) -> String {
    let parts = [("", "AXRole"), ("sub=", "AXSubrole"), ("id=", "AXIdentifier"), ("title=", "AXTitle"), ("label=", "AXDescription"), ("value=", "AXValue"), ("help=", "AXHelp")]
    var out = parts.compactMap { p, a in let t = text(e, a); return t.isEmpty ? nil : p + (a == "AXRole" ? t : "'\(t)'") }
    if let on = value(e, "AXEnabled") as? Bool, !on { out.append("disabled") }
    return out.joined(separator: " ")
}
func walk(_ e: AXUIElement, _ depth: Int, _ visit: (AXUIElement, Int) -> Bool) -> Bool {
    if !visit(e, depth) { return false }
    if depth < 60 { for c in children(e) where !walk(c, depth + 1, visit) { return false } }
    return true
}
func matches(_ wanted: String) -> [AXUIElement] {
    var found: [AXUIElement] = []
    for r in roots() {
        _ = walk(r, 0) { e, _ in
            if ["AXIdentifier", "AXTitle", "AXDescription", "AXValue"].contains(where: { text(e, $0).contains(wanted) }) { found.append(e) }
            return true
        }
    }
    // exact names first
    return found.filter { e in ["AXIdentifier", "AXTitle", "AXDescription", "AXValue"].contains { text(e, $0) == wanted } }
        + found.filter { e in !["AXIdentifier", "AXTitle", "AXDescription", "AXValue"].contains { text(e, $0) == wanted } }
}
func fail(_ message: String) -> Never { print("FAIL \(message)"); exit(1) }
func until(_ seconds: Double, _ done: () -> Bool) -> Int? {
    let start = Date()
    repeat { if done() { return Int(Date().timeIntervalSince(start) * 1000) }; usleep(20_000) } while Date().timeIntervalSince(start) < seconds
    return nil
}
func center(_ e: AXUIElement) -> CGPoint? {
    guard let p = value(e, "AXPosition"), let s = value(e, "AXSize") else { return nil }
    var point = CGPoint.zero, size = CGSize.zero
    AXValueGetValue(p as! AXValue, .cgPoint, &point)
    AXValueGetValue(s as! AXValue, .cgSize, &size)
    return CGPoint(x: point.x + size.width / 2, y: point.y + size.height / 2)
}
func find(_ wanted: String, _ n: Int = 0, pressable: Bool = false) -> AXUIElement {
    var hit: AXUIElement?
    _ = until(3) {
        var list = matches(wanted)
        if pressable {
            let able = list.filter { e in var names: CFArray?; AXUIElementCopyActionNames(e, &names); return (names as? [String] ?? []).contains("AXPress") }
            if !able.isEmpty { list = able }
        }
        hit = n < list.count ? list[n] : nil
        return hit != nil
    }
    guard let hit else { fail("no element '\(wanted)'") }
    return hit
}
func keyFlags(_ names: [String]) -> CGEventFlags {
    let all: [String: CGEventFlags] = ["command": .maskCommand, "shift": .maskShift, "option": .maskAlternate, "control": .maskControl]
    return names.reduce(into: []) { $0.insert(all[$1] ?? []) }
}
func post(_ code: CGKeyCode, _ flags: CGEventFlags, text: String? = nil) {
    for down in [true, false] {
        let e = CGEvent(keyboardEventSource: CGEventSource(stateID: .privateState), virtualKey: code, keyDown: down)!
        e.flags = flags
        if let text { let u = Array(text.utf16); e.keyboardSetUnicodeString(stringLength: u.count, unicodeString: u) }
        e.postToPid(pid)
        usleep(8000)
    }
}
func run(_ a: [String]) {
    switch a[0] {
    case "dump":
        for r in roots() { _ = walk(r, 0) { e, d in
            let l = line(e)
            if a.count < 2 || l.contains(a[1]) { print(String(repeating: " ", count: d) + l) }
            return true
        } }
    case "show" where !matches("nav.views").isEmpty: break
    case "open", "show":
        guard let bar = value(app, "AXExtrasMenuBar"), let item = children(bar as! AXUIElement).first else { fail("no menu bar item") }
        AXUIElementPerformAction(item, "AXPress" as CFString)
    case "wait":
        guard let ms = until(a.count > 2 ? Double(a[2])! : 3, { !matches(a[1]).isEmpty }) else { fail("'\(a[1])' does not show") }
        print("ok '\(a[1])' shows after \(ms) ms")
    case "gone":
        guard let ms = until(a.count > 2 ? Double(a[2])! : 3, { matches(a[1]).isEmpty }) else { fail("'\(a[1])' still shows") }
        print("ok '\(a[1])' is gone after \(ms) ms")
    case "press":
        let r = AXUIElementPerformAction(find(a[1], a.count > 2 ? Int(a[2])! : 0, pressable: true), "AXPress" as CFString)
        if r != .success, r != .cannotComplete { fail("press '\(a[1])': \(r.rawValue)") }
    case "set":
        let label = find(a[1])
        // the field, not the text next to it with the same name
        let e = matches(a[1]).first { ["AXTextField", "AXTextArea"].contains(text($0, "AXRole")) } ?? label
        AXUIElementSetAttributeValue(e, "AXFocused" as CFString, kCFBooleanTrue)
        usleep(100_000)
        let r = AXUIElementSetAttributeValue(e, "AXValue" as CFString, a[2] as CFString)
        if r != .success { fail("set '\(a[1])': \(r.rawValue)") }
    case "focus": AXUIElementSetAttributeValue(find(a[1]), "AXFocused" as CFString, kCFBooleanTrue)
    case "menu":
        let e = find(a[1])
        let popUp = ["AXPopUpButton", "AXMenuButton"].contains(text(e, "AXRole"))
        let first = a.count > 2 ? a[2] : ""
        for _ in 0..<3 { // a menu can open late, or close when the pointer moves: asked again
            DispatchQueue.global().async { AXUIElementPerformAction(e, (popUp ? "AXPress" : "AXShowMenu") as CFString) }
            if until(1.2, { matches(first).contains { text($0, "AXRole") == "AXMenuItem" } }) != nil { break }
        }
        for item in a.dropFirst(2) {
            var hit: AXUIElement?
            _ = until(3) {
                hit = matches(item).first { text($0, "AXRole") == "AXMenuItem" && text($0, "AXTitle") == item }
                return hit != nil
            }
            guard let hit else { fail("no menu item '\(item)'") }
            AXUIElementPerformAction(hit, "AXPress" as CFString)
            usleep(150_000)
        }
    case "key":
        post(CGKeyCode(a[1])!, keyFlags(Array(a.dropFirst(2))))
    case "hotkey":
        // a key press for the whole session: a global hotkey does not see events sent to one app
        let flags = keyFlags(Array(a.dropFirst(2)))
        for down in [true, false] {
            let e = CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(a[1])!, keyDown: down)
            e?.flags = flags
            e?.post(tap: .cghidEventTap)
            usleep(20_000)
        }
    case "type": for ch in a[1] { post(0, [], text: String(ch)) }
    case "at": if let p = center(find(a[1])) { print("\(Int(p.x)) \(Int(p.y))") }
    case "shot":
        let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
        let mine = list.filter { ($0["kCGWindowOwnerPID"] as? Int32) == pid && (($0["kCGWindowBounds"] as? [String: Double])?["Height"] ?? 0) > 60 }
        guard let id = mine.first?["kCGWindowNumber"] as? Int else { fail("no window to picture") }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        p.arguments = ["-x", "-o", "-l", String(id), a[1]]
        try! p.run()
        p.waitUntilExit()
    case "sleep": usleep(UInt32(Double(a[1])! * 1_000_000))
    default: fail("unknown command \(a[0])")
    }
}
for command in args.split(separator: "--") where !command.isEmpty { run(Array(command)) }
