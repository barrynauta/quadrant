import AppKit
import QuadrantCore
import SwiftUI

public enum QuadrantMain {
    /// Starts the app; never returns.
    @MainActor public static func run() {
        let shell = Shell(seams: Seams())
        NSApplication.shared.delegate = shell
        NSApplication.shared.setActivationPolicy(.accessory)
        withExtendedLifetime(shell) { NSApplication.shared.run() }
    }
}

/// A borderless panel takes the keyboard only because this says so; the app in front stays active.
final class CapturePanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

/// The windows of the app: menu bar item, popover, window, settings, capture box and alerts.
@MainActor final class Shell: NSObject, NSApplicationDelegate, NSWindowDelegate, NSPopoverDelegate, Surfaces {
    let model: AppModel
    private var status: StatusItem?
    private let popover = NSPopover()
    private var endsFirstRun = false
    private var appearanceWatch: NSKeyValueObservation?
    private var window: NSWindow?
    private var settingsWindow: NSWindow?
    private var panel: CapturePanel?
    private lazy var hotkeys = HotkeyCenter(seams: model.seams) { [weak self] in self?.model.openCapture() }
    private var monitor: Any?
    private var clicks: [Any] = []
    private var termination: (any DispatchSourceSignal)?
    private var panelAnswers: [String]
    private var skipQuitQuestion = false

    init(seams: Seams) {
        model = AppModel(seams: seams)
        panelAnswers = seams.value("QUADRANT_PANEL_FIXTURE")?.split(whereSeparator: { $0 == "|" || $0.isNewline }).map(String.init) ?? []
        super.init()
        model.surfaces = self
    }

    // MARK: launch and quit

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MenuBuilder.main(self)
        status = StatusItem(model: model, onClick: { [weak self] in self?.togglePopover() }, menu: { [weak self] in self.map { MenuBuilder.more($0) } ?? NSMenu() })
        // closed by a click elsewhere, by Escape or by the menu bar item; another app that comes to
        // the front by itself (a script, a notification) does not take it away
        popover.behavior = .applicationDefined
        popover.delegate = self
        popover.animates = false
        // a popover takes the look of the menu bar item, which follows the wallpaper and not the theme
        appearanceWatch = NSApp.observe(\.effectiveAppearance, options: [.initial]) { [weak self] app, _ in
            MainActor.assumeIsolated { self?.popover.appearance = app.effectiveAppearance }
        }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let handled = MainActor.assumeIsolated { self?.handle(event) ?? false }
            return handled ? nil : event
        }
        model.notifier.onClick = { [weak self] in self?.model.show(.day); self?.openPopover() }
        model.notifier.onRefused = { [weak self] in self?.model.noticeNotificationsOff() }
        signal(SIGTERM, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        source.setEventHandler { [weak self] in
            MainActor.assumeIsolated {
                self?.skipQuitQuestion = true
                self?.quit()
            }
        }
        source.resume()
        termination = source
        Task { await model.start() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openWindow()
        return false
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard let url = urls.last else { return }
        Task {
            for _ in 0..<100 where model.phase == .loading { try? await Task.sleep(for: .milliseconds(50)) }
            guard model.phase != .firstRun else { return openWindow() }
            model.follow(DeepLink(url))
            if window?.isVisible == true { bring(window) } else { openPopover() }
        }
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if !skipQuitQuestion, let body = quitWarning, !askQuit(body) { return .terminateCancel }
        Task {
            // a save that runs is waited for; it has its own time limit
            let known = quitWarning
            while !model.pending.isEmpty || model.capture.saving { try? await Task.sleep(for: .milliseconds(50)) }
            // a save that failed only now is asked about too
            if !skipQuitQuestion, let body = quitWarning, body != known, !askQuit(body) { return NSApp.reply(toApplicationShouldTerminate: false) }
            if let window, model.phase != .firstRun { await saveFrame(window.frame) }
            model.handoff.clearPasteboard()
            hotkeys.release()
            await model.logNow([LogEvent(event: "quit")])
            NSApp.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    private func askQuit(_ body: String) -> Bool { ask(TX("quit.title"), body, [TX("common.cancel"), TX("quit.confirm")], destructive: 1).isSecond }

    private func saveFrame(_ f: NSRect) async {
        await model.saveSetting("windowFrame", label: TX("app.name")) {
            $0["windowFrame"] = ["x": f.minX, "y": f.minY, "width": f.width, "height": f.height].mapValues { Double($0) }
        }
    }

    /// SF5: names what a quit would lose (US-49 AC9).
    var quitWarning: String? {
        var titles: [String] = [], day = false, setting: String?
        for failure in model.failures {
            switch failure.kind {
            case .task(let title): titles.append(title)
            case .day: day = true
            case .setting(let label): setting = label
            }
        }
        if model.capture.failure != nil { titles.append(model.capture.title) }
        if titles.count == 1 { return TX("quit.body", ["title": titles[0]]) }
        if titles.count > 1 { return TX("quit.body.other", ["count": String(titles.count), "titles": titles.joined(separator: ", ")]) }
        if day { return TX("quit.body.day") }
        return setting.map { TX("quit.body.settings", ["setting": $0]) }
    }

    // MARK: keys

    /// Escape first reverts an edit, then closes the popover or the capture box; Command-Return saves a description.
    private func handle(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if event.keyCode == 53, flags.isDisjoint(with: [.command, .control, .option]) {
            if event.window === panel, panel != nil { model.cancelCapture(); return true }
            if event.window !== settingsWindow || settingsWindow == nil, model.escape() { return true }
            guard popover.isShown else { return false }
            closePopover()
            return true
        }
        if event.keyCode == 36 || event.keyCode == 76, flags.contains(.command), let key = model.focusedDraft {
            model.commit(key)
            return true
        }
        return false
    }

    // MARK: SF1 popover

    func togglePopover() {
        guard model.phase != .firstRun else { return openWindow() }
        popover.isShown ? closePopover() : openPopover()
    }

    func openPopover() {
        guard let button = status?.item.button, !popover.isShown else { return }
        model.popoverOpenedAt = ContinuousClock.now
        model.timePassed()
        let host = NSHostingController(rootView: MainPage(model: model, inWindow: false).frame(width: Token.size.popover.width, height: Token.size.popover.height))
        popover.contentViewController = host
        popover.contentSize = Token.size.popover
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        host.view.window?.makeKey()
        watchClicks()
        surfacesChanged()
    }

    /// A click in another app, on the desktop or in another window of Quadrant closes the popover.
    /// Its menus, its own popovers and the menu bar item are not elsewhere.
    private func watchClicks() {
        guard clicks.isEmpty else { return }
        let kinds: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        let outside = NSEvent.addGlobalMonitorForEvents(matching: kinds) { [weak self] _ in
            MainActor.assumeIsolated { self?.closePopover() }
        }
        let inside = NSEvent.addLocalMonitorForEvents(matching: kinds) { [weak self] event in
            MainActor.assumeIsolated {
                guard let self, let clicked = event.window, clicked === self.window || clicked === self.settingsWindow else { return }
                self.closePopover()
            }
            return event
        }
        clicks = [outside, inside].compactMap(\.self)
    }

    func closePopover() { popover.performClose(nil) }

    func popoverDidClose(_ notification: Notification) {
        clicks.forEach(NSEvent.removeMonitor)
        clicks = []
        popover.contentViewController = nil // the views go; the model keeps every edit (P8)
        surfacesChanged()
    }

    private func surfacesChanged() {
        let wasVisible = model.surfaceVisible
        model.surfaceVisible = popover.isShown || window?.isVisible == true
        if model.surfaceVisible, !wasVisible { model.refreshWaiting() } // CR-18
        model.detached = window?.isVisible == true
        guard model.surfaceVisible else {
            model.noticesExpanded = false
            return
        }
        model.pulseNotices()
        model.askCopies()
    }

    // MARK: SF2 window

    func openWindow() {
        closePopover()
        NSApp.setActivationPolicy(.regular)
        if window == nil {
            let host = NSHostingController(rootView: MainPage(model: model, inWindow: true)
                .frame(minWidth: Token.size.windowMin.width, maxWidth: .infinity, minHeight: Token.size.windowMin.height, maxHeight: .infinity))
            host.sceneBridgingOptions = [.toolbars]
            host.sizingOptions = [.minSize]
            let made = NSWindow(contentViewController: host)
            made.title = TX("app.name")
            made.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            made.contentMinSize = Token.size.windowMin
            made.isReleasedWhenClosed = false
            made.delegate = self
            made.setAccessibilityIdentifier("window")
            place(made)
            window = made
        }
        bring(window)
        surfacesChanged()
    }

    private func place(_ window: NSWindow) {
        if let f = model.settings.windowFrame {
            window.setFrame(NSRect(x: f.x, y: f.y, width: f.width, height: f.height), display: false)
            if NSScreen.screens.contains(where: { $0.visibleFrame.intersects(window.frame) }) { return }
        }
        window.setContentSize(Token.size.windowDefault)
        window.center()
    }

    private func bring(_ window: NSWindow?) {
        NSApp.activate()
        window?.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow else { return }
        if closing === settingsWindow {
            settingsWindow = nil
        } else if closing === window {
            let f = closing.frame
            window = nil
            // the first run has its own window; its place is not the user's choice
            if model.phase != .firstRun, !endsFirstRun { Task { await saveFrame(f) } }
            endsFirstRun = false
        }
        if window == nil { NSApp.setActivationPolicy(.accessory) }
        surfacesChanged()
    }

    /// Start of the first run: the window goes and Quadrant is menu bar only (V2).
    func firstRunEnded() {
        endsFirstRun = window != nil
        window?.close()
    }

    // MARK: SF3 settings

    func openSettings(_ tab: SettingsTab) {
        model.settingsTab = tab
        closePopover()
        if settingsWindow == nil {
            let host = NSHostingController(rootView: SettingsPage(model: model))
            let made = NSWindow(contentViewController: host)
            made.title = TX("settings.title")
            made.styleMask = [.titled, .closable]
            made.isReleasedWhenClosed = false
            made.delegate = self
            made.setAccessibilityIdentifier("settingsWindow")
            made.center()
            settingsWindow = made
        }
        bring(settingsWindow)
    }

    // MARK: SF4 capture box

    func showCapture() {
        if panel == nil {
            let made = CapturePanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            made.level = .floating
            made.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            made.isOpaque = false
            made.backgroundColor = .clear
            made.hasShadow = true
            made.isReleasedWhenClosed = false
            made.hidesOnDeactivate = false
            made.title = TX("capture.placeholder")
            made.setAccessibilityIdentifier("capturePanel")
            panel = made
        }
        guard let panel else { return }
        if panel.contentViewController == nil {
            let host = NSHostingController(rootView: CapturePage(model: model))
            host.sizingOptions = [.preferredContentSize]
            panel.contentViewController = host
        }
        panel.layoutIfNeeded()
        if let screen = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: screen.midX - panel.frame.width / 2, y: screen.minY + screen.height * 2 / 3))
        }
        panel.makeKeyAndOrderFront(nil)
    }

    /// The app in front never lost its place, so it has the keyboard again.
    func closeCapture() {
        panel?.orderOut(nil)
        panel?.contentViewController = nil
    }

    // MARK: panels, alerts, appearance

    /// From the run loop, never from inside a dispatch block: the reply to a late termination needs the main queue.
    func quit() { NSApp.perform(#selector(NSApplication.terminate(_:)), with: nil, afterDelay: 0) }
    func hotkeyRegister(_ hotkey: Hotkey) -> Bool { hotkeys.register(hotkey) }

    func applyTheme(_ theme: ThemeChoice) {
        let name: NSAppearance.Name? = theme == .light ? .aqua : theme == .dark ? .darkAqua : nil
        NSApp.appearance = name.flatMap(NSAppearance.init(named:))
    }

    /// The next answer of `QUADRANT_PANEL_FIXTURE`; the last one repeats.
    private func fixtureAnswer() -> URL?? {
        guard let answer = panelAnswers.first else { return nil }
        if panelAnswers.count > 1 { panelAnswers.removeFirst() }
        return .some(answer == "cancel" ? nil : URL(fileURLWithPath: answer))
    }

    private func pick(folders: Bool, at start: URL?) async -> URL? {
        if let answer = fixtureAnswer() { return answer }
        let panel = NSOpenPanel()
        panel.canChooseDirectories = folders
        panel.canChooseFiles = !folders
        panel.canCreateDirectories = folders
        panel.allowsMultipleSelection = false
        panel.showsHiddenFiles = !folders
        panel.directoryURL = start
        NSApp.activate()
        return await panel.begin() == .OK ? panel.url : nil
    }

    func pickFolder(startingAt start: URL?) async -> URL? { await pick(folders: true, at: start) }
    func pickFile() async -> URL? { await pick(folders: false, at: nil) }

    private func ask(_ title: String, _ body: String, _ buttons: [String], destructive: Int? = nil) -> NSApplication.ModalResponse {
        NSApp.activate()
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = body
        for (n, text) in buttons.enumerated() { alert.addButton(withTitle: text).hasDestructiveAction = n == destructive }
        return alert.runModal()
    }

    /// SF6: asked once per file; the answer is kept as a setting (US-49 AC11 to AC14).
    func askCopyQuestion(board: String, file: String) async -> Bool {
        ask(TX("copy.title", ["file": file]), TX("copy.body", ["board": board]), [TX("copy.isCopy"), TX("copy.isBoard")]) == .alertFirstButtonReturn
    }

    /// CR-N1: Cancel is the default button.
    func askDeleteBoard(title: String) async -> Bool {
        ask(TX("boards.delete.title", ["board": title]), TX("boards.delete.body"), [TX("common.cancel"), TX("boards.delete.confirm")], destructive: 1).isSecond
    }

    // MARK: menu actions

    @objc func menuRefresh() { model.refresh() }
    @objc func menuPomodoro() { model.pomodoro() }
    @objc func menuDone() { model.openDone(); if window == nil { openPopover() } }
    @objc func menuDetach() { openWindow() }
    @objc func menuSettings() { openSettings(.general) }
    @objc func menuQuit() { quit() }
    @objc func menuClose() { popover.isShown ? closePopover() : NSApp.keyWindow?.performClose(nil) }
}

extension NSApplication.ModalResponse {
    var isSecond: Bool { self == .alertSecondButtonReturn }
}

@MainActor enum MenuBuilder {
    private static func item(_ title: String, _ action: Selector?, _ key: String = "", _ target: AnyObject? = nil) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = target
        return item
    }

    /// The right-click menu of MB1: the items of the more menu.
    static func more(_ shell: Shell) -> NSMenu {
        let menu = NSMenu()
        if shell.model.phase != .firstRun {
            menu.addItem(item(TX("menu.refresh"), #selector(Shell.menuRefresh), "", shell))
            menu.addItem(item(TX("menu.pomodoro"), #selector(Shell.menuPomodoro), "", shell))
            menu.addItem(item(TX("menu.done"), #selector(Shell.menuDone), "", shell))
            menu.addItem(.separator())
            menu.addItem(item(TX("menu.detach"), #selector(Shell.menuDetach), "", shell))
        }
        menu.addItem(item(TX("menu.settings"), #selector(Shell.menuSettings), "", shell))
        menu.addItem(item(TX("menu.quit"), #selector(Shell.menuQuit), "", shell))
        return menu
    }

    /// The main menu holds the shortcuts, and the standard Edit items text fields need.
    static func main(_ shell: Shell) -> NSMenu {
        let bar = NSMenu()
        func add(_ title: String, _ items: [NSMenuItem]) {
            let menu = NSMenu(title: title)
            items.forEach(menu.addItem)
            let holder = NSMenuItem()
            holder.submenu = menu
            bar.addItem(holder)
        }
        add(TX("app.name"), [item(TX("menu.settings"), #selector(Shell.menuSettings), ",", shell), .separator(), item(TX("menu.quit"), #selector(Shell.menuQuit), "q", shell)])
        add("Edit", [
            item("Undo", Selector(("undo:")), "z"), item("Redo", Selector(("redo:")), "Z"), .separator(),
            item("Cut", #selector(NSText.cut(_:)), "x"), item("Copy", #selector(NSText.copy(_:)), "c"),
            item("Paste", #selector(NSText.paste(_:)), "v"), item("Select All", #selector(NSText.selectAll(_:)), "a"),
        ])
        add("View", [item(TX("menu.refresh"), #selector(Shell.menuRefresh), "r", shell)])
        add("Window", [item("Close", #selector(Shell.menuClose), "w", shell)])
        return bar
    }
}
