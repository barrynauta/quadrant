import AppKit
import QuadrantCore
import SwiftUI

/// Icon and word together: a state is never colour alone (US-20 AC6).
struct Marker: View {
    let icon: String
    let text: String
    var tint = Token.color.textSecondary
    var label: String?

    var body: some View {
        HStack(spacing: Token.space.xs) {
            Image(systemName: icon).foregroundStyle(tint).accessibilityHidden(true)
            Text(text).foregroundStyle(Token.color.textSecondary)
        }
        .font(Token.type.caption)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label ?? text)
        .accessibilityAddTraits(.isStaticText)
    }
}

struct SavingMarker: View {
    var title: String?
    var body: some View { Marker(icon: Token.icon.saving, text: TX("common.saving"), label: title.map { TX("common.saving.aria", ["title": $0]) }) }
}

/// A line with an icon by kind: board states, refusals and hints.
struct StateLine: View {
    let icon: String
    let tint: Color
    let text: String
    var id = "stateLine"

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Token.space.s) {
            Image(systemName: icon).foregroundStyle(tint).accessibilityHidden(true)
            Text(text).font(Token.type.callout).foregroundStyle(Token.color.textPrimary).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(id)
        }
    }
}

struct RefusalLine: View {
    let text: String
    var body: some View { StateLine(icon: Token.icon.noticeError, tint: Token.color.noticeError, text: text, id: "refusal") }
}

struct LinkButton: View {
    let text: String
    let action: () -> Void
    var body: some View { Button(text, action: action).buttonStyle(.link).accessibilityIdentifier(text) }
}

/// Why a write control is off, in its help text and its name (P1, full-r1 K36).
struct WriteControl: ViewModifier {
    let label: String
    let reason: String?
    func body(content: Content) -> some View {
        content.disabled(reason != nil).help(reason ?? label).accessibilityLabel(reason.map { "\(label). \($0)" } ?? label)
    }
}

extension View {
    func writeControl(_ label: String, _ reason: String?) -> some View { modifier(WriteControl(label: label, reason: reason)) }
}

extension AppModel {
    /// The reason a board is read only, or nil when it can be written.
    func readOnlyReason(_ board: String) -> String? {
        guard isReadOnly(board: board) else { return nil }
        if contents[board]?.readOnly == true { return TX("notice.newerVersion", ["file": boards.first { $0.id == board }?.file.lastPathComponent ?? board]) }
        return TX("board.unreadable", ["board": title(ofBoard: board)])
    }

    /// A click on the count, then the first drawn row (US-21 AC2).
    func rowDrawn() {
        guard let started = popoverOpenedAt else { return }
        popoverOpenedAt = nil
        DispatchQueue.main.async { [seams] in Timing.record("popoverToRow", since: started, seams) }
    }

    /// What Escape does before it closes the popover: revert the edit, or close the editor.
    func escape() -> Bool {
        if editor != nil { editor = nil; return true }
        // only the field of the item on screen: a hidden edit is never dropped (US-09 AC9)
        guard let key = focusedDraft, pushed.last == .item(key.ref) else { return false }
        return revert(key)
    }
}

/// The dragged task, as text of this app only.
enum DragText {
    static let prefix = "quadrant-task:"
    static func make(_ t: TaskItem) -> String { prefix + (t.id ?? "\(t.boardId)/\(t.hash)") }

    @MainActor static func task(_ text: String?, in model: AppModel) -> TaskItem? {
        guard let text, text.hasPrefix(prefix) else { return nil }
        let rest = String(text.dropFirst(prefix.count))
        for board in model.shownBoards { if let t = model.tasks(of: board.id).first(where: { make($0) == prefix + rest }) { return t } }
        return nil
    }
}

/// P3: the date in place, with Today and No date.
struct DateChooser: View {
    let model: AppModel
    let due: LocalDate?
    let pick: (LocalDate?) -> Void
    @State private var chosen = Date()

    var body: some View {
        VStack(spacing: Token.space.m) {
            DatePicker(TX("item.due"), selection: Binding(get: { chosen }, set: { chosen = $0; pick(TimeMath.localDate($0, in: model.zone)) }), displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .environment(\.timeZone, model.zone)
                .accessibilityLabel(TX("item.due"))
            HStack {
                Button(TX("date.today")) { pick(model.today) }
                Spacer()
                Button(TX("date.clear")) { pick(nil) }
            }
        }
        .padding(Token.space.l)
        .onAppear { chosen = TimeMath.instant(due ?? model.today, minute: 720, in: model.zone) }
    }
}

// MARK: P1 task row

struct TaskRow: View {
    let model: AppModel
    let task: TaskItem
    @State private var picksDate = false

    private var reason: String? { model.readOnlyReason(task.boardId) }
    private var overdue: Bool { TaskOrder.overdueDays(task, today: model.today) != nil }
    private var saving: Bool { model.isSaving(task) }
    private var dateText: String { task.due.map(model.formats.day) ?? TX("row.noDate") }
    private var tint: Color? { Token.quadrant.tint(task.quadrantKey, in: model.settings.quadrants) }
    private var stateWord: String { TX(task.state == .inProgress ? "state.inProgress" : "state.open") }

    private var label: String {
        var parts = [task.title, model.title(ofBoard: task.boardId), dateText]
        if overdue { parts.append(TX("row.overdue")) }
        if task.state == .inProgress { parts.append(TX("row.inProgress")) }
        if let start = model.onDayStart(task) { parts.append(TX("row.onDay.aria", ["time": model.formats.time(minute: start)])) }
        if saving { parts.append(TX("common.saving")) }
        return parts.joined(separator: ", ")
    }

    var body: some View {
        HStack(alignment: .center, spacing: Token.space.m) {
            Button { model.markDone(task) } label: {
                Image(systemName: task.state == .inProgress ? Token.icon.inProgress : Token.icon.open).font(Token.type.title)
                    .foregroundStyle(task.state == .inProgress ? Token.color.inProgress : (tint ?? Token.color.textSecondary)).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .writeControl(TX("row.done.aria", ["title": task.title, "state": stateWord]), saving ? TX("common.saving") : reason)
            .accessibilityIdentifier("row.done")
            if let tint { RoundedRectangle(cornerRadius: 2).fill(tint).frame(width: 5, height: 40).accessibilityHidden(true) }
            VStack(alignment: .leading, spacing: Token.space.xs) {
                Button { model.open(TaskRef(task)) } label: {
                    Text(task.title).font(Token.type.body).foregroundStyle(Token.color.textPrimary).lineLimit(2).multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .contextMenu { menu } // on the button too, so "show menu" of assistive tools works on it
                .accessibilityLabel(label)
                .accessibilityIdentifier("row.open")
                details
            }
        }
        .padding(.horizontal, Token.space.l)
        .padding(.vertical, Token.space.m)
        .overlay(alignment: .bottom) { Rectangle().fill(Token.color.separator).frame(height: Token.size.hairline) } // flat rows with a divider (Focus Board)
        .contentShape(Rectangle())
        .contextMenu { menu }
        .draggable(DragText.make(task))
        .onAppear { model.rowDrawn() }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("row")
    }

    private var menu: some View { TaskMenu(model: model, task: task, reason: reason) { picksDate = true } }

    private var details: some View {
        HStack(spacing: Token.space.m) {
            // Focus Board style: a chip with the board, tinted in the quadrant colour
            Text(task.boardId).font(Token.type.callout.weight(.medium)).foregroundStyle(Token.color.textPrimary).lineLimit(1)
                .padding(.horizontal, 8).padding(.vertical, 1).background((tint ?? Token.color.textSecondary).opacity(0.25), in: Capsule()).accessibilityHidden(true)
            Button { picksDate = true } label: { Text(dateText).foregroundStyle(Token.color.textSecondary).fixedSize().contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .writeControl(task.due == nil ? TX("row.date.none.aria") : TX("row.date.aria", ["date": dateText]), reason)
                .accessibilityIdentifier("row.date")
                .popover(isPresented: $picksDate) {
                    DateChooser(model: model, due: task.due) { picksDate = false; model.setDue(task, $0) }
                }
            Spacer(minLength: Token.space.none)
            markers
        }
        .font(Token.type.caption)
    }

    @ViewBuilder private var markers: some View {
        if overdue { Marker(icon: Token.icon.overdue, text: TX("row.overdue"), tint: Token.color.overdue, label: TX("row.overdue.aria", ["date": dateText])) }
        if task.state == .inProgress { Marker(icon: Token.icon.inProgress, text: TX("row.inProgress"), tint: Token.color.inProgress) }
        if let start = model.onDayStart(task) {
            let time = model.formats.time(minute: start)
            Marker(icon: Token.icon.onDay, text: TX("row.onDay", ["time": time]), label: TX("row.onDay.aria", ["time": time]))
        }
        if saving { SavingMarker(title: task.title) }
    }
}

/// R9: every drag and every action of a row has its menu item (US-20 AC7).
struct TaskMenu: View {
    let model: AppModel
    let task: TaskItem
    let reason: String?
    let changeDate: () -> Void

    var body: some View {
        Button(TX("rowMenu.open")) { model.open(TaskRef(task)) }
        if task.id != nil, task.state != .done { Button(TX("rowMenu.focusNow")) { model.focusNow(task) } } // operator patch CR-10
        Group {
            Button(TX("rowMenu.markDone")) { model.markDone(task) }
            Menu(TX("rowMenu.moveTo")) {
                ForEach(model.settings.quadrants, id: \.key) { q in Button(q.label) { model.moveTo(quadrant: q.key, task) } }
                Button(TX("rowMenu.unsorted")) { model.moveTo(quadrant: nil, task) }
            }
            if model.onDayStart(task) == nil {
                Button(TX("rowMenu.sendToDay")) { model.sendToDay(task) }.disabled(task.id == nil)
            } else {
                Button(TX("rowMenu.takeOffDay")) { model.takeOffDay(task) }
            }
            if task.id != nil { Button(TX("rowMenu.sendToClaude")) { model.handoff.send(task) }.disabled(model.handoffBusy) }
            Button(TX("rowMenu.changeDate"), action: changeDate)
        }
        .disabled(reason != nil)
        .help(reason ?? "")
    }
}

/// Rows below one another. A long list draws its first rows at once and the rest right after, a few
/// at a time, so every task can be read through accessibility too (US-04 AC12). A home list over
/// 60 tasks, or a board far over its capacity, draws only what is on screen.
struct TaskList: View {
    let model: AppModel
    let tasks: [TaskItem]
    /// The matrix draws every row of its board; the home lists of all boards only what is on screen.
    var whole = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var drawn = TaskList.batch

    private static let batch = 40
    private var lazy: Bool { tasks.count > (whole ? 2 * Limits.tasksPerBoard : 60) }

    var body: some View {
        Group {
            if lazy { LazyVStack(spacing: Token.space.none) { rows(tasks) } } else { VStack(spacing: Token.space.none) { rows(tasks.prefix(drawn)) } }
        }
        .task(id: tasks.count) {
            while !lazy, drawn < tasks.count {
                try? await Task.sleep(for: .milliseconds(16))
                if Task.isCancelled { return }
                drawn *= 2
            }
        }
        .animation(Token.motion.move(reduced: reduced || tasks.count > 200), value: tasks.map(\.id))
    }

    private func rows(_ list: some RandomAccessCollection<TaskItem>) -> some View { ForEach(list, id: \.rowKey) { TaskRow(model: model, task: $0) } }
}

extension TaskItem {
    var rowKey: String { id ?? "\(boardId)/\(hash)" }
}

/// P11: what the horizon hides, and the quick switch.
struct HiddenCountLine: View {
    let model: AppModel
    let hidden: Int

    var body: some View {
        if model.showAllDates {
            if model.settings.horizon.days != nil { line(Token.icon.shown, "horizon.switched", "horizon.switched.aria", [:]) }
        } else if hidden > 0 {
            let key = hidden == 1 ? "horizon.hidden.one" : "horizon.hidden.other"
            line(Token.icon.hidden, key, key + ".aria", ["count": String(hidden)])
        }
    }

    private func line(_ icon: String, _ key: String, _ aria: String, _ values: [String: String]) -> some View {
        Button { model.showAllDates.toggle() } label: {
            HStack(spacing: Token.space.s) {
                Image(systemName: icon)
                Text(TX(key, values))
            }
            .font(Token.type.callout).foregroundStyle(Token.color.accent).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(TX(aria, values))
        .accessibilityIdentifier("horizon.line")
    }
}

struct NoBoardsShown: View {
    let model: AppModel
    var body: some View {
        VStack(spacing: Token.space.m) {
            Text(TX("home.noBoardsShown")).font(Token.type.body).foregroundStyle(Token.color.textSecondary)
            LinkButton(text: TX("common.chooseBoards")) { model.surfaces?.openSettings(.boards) }
        }
        .frame(maxWidth: .infinity)
        .padding(Token.space.xxl)
    }
}

// MARK: P2 notices

struct NoticeStack: View {
    let model: AppModel
    @Environment(\.accessibilityReduceMotion) private var reduced

    private var shown: [NoticeItem] { model.shownNotices }

    var body: some View {
        if !model.notices.isEmpty {
            Group {
                if model.noticesExpanded, model.notices.count > 3 {
                    ScrollView { cards }.frame(maxHeight: Token.size.popover.height / 2)
                } else { cards }
            }
            .padding(.horizontal, Token.space.l)
            .padding(.bottom, Token.space.m)
            .animation(Token.motion.notice(reduced: reduced), value: model.notices.map(\.id))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("notices")
        }
    }

    private var cards: some View {
        VStack(spacing: Token.space.s) {
            ForEach(shown) { NoticeCard(model: model, notice: $0) }
            let more = model.notices.count - shown.count
            if more > 0 {
                let form = more == 1 ? "one" : "other"
                Button(TX("notice.more.\(form)", ["count": String(more)])) { model.noticesExpanded = true }
                    .buttonStyle(.link)
                    .accessibilityLabel(TX("notice.more.aria.\(form)", ["count": String(more)]))
            }
        }
    }
}

struct NoticeCard: View {
    let model: AppModel
    let notice: NoticeItem

    private var icon: (String, Color) {
        switch notice.level {
        case .error: return (Token.icon.noticeError, Token.color.noticeError)
        case .warning: return (Token.icon.noticeWarning, Token.color.noticeWarning)
        case .info: return (Token.icon.noticeInfo, Token.color.noticeInfo)
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: Token.space.m) {
            Image(systemName: icon.0).foregroundStyle(icon.1).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Token.space.s) {
                Text(notice.text).font(Token.type.callout).foregroundStyle(Token.color.textPrimary).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("notice.\(notice.kind)")
                if !notice.actions.isEmpty {
                    HStack(spacing: Token.space.m) {
                        ForEach(Array(notice.actions.enumerated()), id: \.offset) { _, action in
                            Button(title(action)) { model.act(action, on: notice) }.controlSize(.small)
                        }
                    }
                }
            }
            Spacer(minLength: Token.space.none)
            if notice.failure == nil {
                Button { model.dismiss(notice) } label: { Image(systemName: Token.icon.dismiss).font(Token.type.caption).contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(TX("common.dismiss.aria", ["notice": notice.text]))
                    .help(TX("common.dismiss.aria", ["notice": notice.text]))
            }
        }
        .padding(Token.space.m)
        .background(Token.color.noticeBackground, in: RoundedRectangle(cornerRadius: Token.radius.card))
        .overlay(RoundedRectangle(cornerRadius: Token.radius.card).strokeBorder(icon.1, lineWidth: Token.size.hairline))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("notice")
    }

    private func title(_ action: NoticeItem.Action) -> String {
        switch action {
        case .retry: return TX("common.retry")
        case .discard: return TX("common.discard")
        case .showInFinder: return TX("common.showInFinder")
        case .openSettings: return TX("common.openSettings")
        }
    }
}
