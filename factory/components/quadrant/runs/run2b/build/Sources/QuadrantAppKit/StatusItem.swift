import AppKit
import QuadrantCore

/// MB1: the icon, the running timer and the mark of a waiting notice, with one accessible name per state.
@MainActor final class StatusItem: NSObject {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let model: AppModel
    private let onClick: () -> Void
    private let menu: () -> NSMenu
    private var drawn: State?

    init(model: AppModel, onClick: @escaping () -> Void, menu: @escaping () -> NSMenu) {
        self.model = model
        self.onClick = onClick
        self.menu = menu
        super.init()
        guard let button = item.button else { return }
        button.target = self
        button.action = #selector(clicked)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.imagePosition = .imageLeading
        button.font = Token.type.menubar
        button.setAccessibilityIdentifier("menubar")
        follow()
    }

    @objc private func clicked() {
        guard NSApp.currentEvent?.type == .rightMouseUp else { return onClick() }
        item.menu = menu()
        item.button?.performClick(nil)
        item.menu = nil
    }

    /// Redraws only when something it shows changed (US-21 AC8).
    private func follow() {
        withObservationTracking { draw() } onChange: { [weak self] in
            Task { @MainActor in self?.follow() }
        }
    }

    private func draw() {
        let state = Self.state(timer: model.timer, now: model.now, notices: model.waitingNotices)
        guard let button = item.button, state != drawn else { return }
        drawn = state
        button.image = Self.image(state.icon, mark: state.mark)
        button.title = state.title
        button.setAccessibilityLabel(state.label)
        button.toolTip = state.label
    }

    struct State: Equatable {
        var icon: String
        var title: String
        var label: String
        var mark: Bool
    }

    static func state(timer: TimerView, now: Date, notices: Int) -> State {
        let count = ["count": String(notices)]
        guard let active = timer.active else {
            let label = notices == 0 ? TX("menubar.icon.aria") : notices == 1 ? TX("menubar.notices.one.aria") : TX("menubar.notices.other.aria", count)
            return State(icon: Token.icon.menubar, title: "", label: label, mark: notices > 0)
        }
        let minutes = ["minutes": String(active.minutes(now: now)), "phase": TX(active.isBreak ? "timer.break" : "timer.focus")]
        let title = active.paused ? TX("menubar.timer.paused") : TX("menubar.timer", minutes)
        var label = active.paused ? TX("menubar.timer.paused.aria") : TX("menubar.timer.aria", minutes)
        if notices > 0, !active.paused { label = TX("menubar.timerNotices.aria", minutes.merging(count) { a, _ in a }) }
        return State(icon: Token.icon.menubarTimer, title: " " + title, label: label, mark: notices > 0)
    }

    /// A template image; the mark is a dot at the top right.
    static func image(_ name: String, mark: Bool) -> NSImage {
        let symbol = NSImage(systemSymbolName: name, accessibilityDescription: nil) ?? NSImage()
        guard mark else { symbol.isTemplate = true; return symbol }
        let size = NSSize(width: symbol.size.width + Token.space.s, height: symbol.size.height + Token.space.xs)
        let image = NSImage(size: size, flipped: false) { _ in
            symbol.draw(in: NSRect(origin: .zero, size: symbol.size))
            NSColor.black.setFill()
            let d = Token.space.s + Token.space.xs
            NSBezierPath(ovalIn: NSRect(x: size.width - d, y: size.height - d, width: d, height: d)).fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
