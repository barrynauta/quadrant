import QuadrantCore
import SwiftUI

/// V3 Item view. Choices save at once; typed fields save with Return, the description with Command-Return (V6).
struct ItemPage: View {
    let model: AppModel
    let ref: TaskRef

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Token.space.l) {
                BackButton(model: model)
                if let gone = model.goneItems[ref] {
                    StateLine(icon: Token.icon.noticeInfo, tint: Token.color.noticeInfo, text: model.goneText(gone), id: "item.gone")
                    ItemFields(model: model, ref: ref, task: gone.task, reason: model.goneText(gone))
                } else if let task = model.task(ref) {
                    if model.conflicts[ref] != nil { ConflictCard(model: model, ref: ref, title: task.title) }
                    ItemFields(model: model, ref: ref, task: task, reason: model.readOnlyReason(task.boardId))
                }
            }
            .padding(Token.space.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onAppear { model.settleOpenItems() }
        .accessibilityElement(children: .contain).accessibilityIdentifier("item")
    }
}

struct BackButton: View {
    let model: AppModel

    private var origin: String {
        if model.pushed.count > 1, case .done = model.pushed[model.pushed.count - 2] { return TX("menu.done") }
        switch model.view {
        case .home: return TX("nav.home")
        case .matrix: return TX("nav.matrix")
        case .day: return TX("nav.day")
        }
    }

    var body: some View {
        Button { model.back() } label: { Label(TX("item.back"), systemImage: Token.icon.back) }
            .buttonStyle(.link)
            .accessibilityLabel(TX("item.back.aria", ["view": origin]))
            .accessibilityIdentifier("item.back")
    }
}

/// E15: both versions of a task that changed while text was typed.
struct ConflictCard: View {
    let model: AppModel
    let ref: TaskRef
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.m) {
            StateLine(icon: Token.icon.noticeWarning, tint: Token.color.noticeWarning,
                      text: TX("item.conflict", ["title": title, "writer": model.conflicts[ref] ?? ""]), id: "item.conflict")
            HStack {
                Button(TX("item.conflict.mine")) { model.keepMine(ref) }
                Button(TX("item.conflict.theirs")) { model.useTheirs(ref) }
            }
        }
        .padding(Token.space.m)
        .background(Token.color.noticeBackground, in: RoundedRectangle(cornerRadius: Token.radius.card))
        .overlay(RoundedRectangle(cornerRadius: Token.radius.card).strokeBorder(Token.color.noticeWarning, lineWidth: Token.size.hairline))
    }
}

struct ItemFields: View {
    let model: AppModel
    let ref: TaskRef
    let task: TaskItem
    let reason: String?
    @State private var picksDate = false
    @State private var asksMinutes = false
    @State private var minutes = ""
    @State private var minutesRefusal: String?

    private var saving: Bool { model.isSaving(task) }

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.l) {
            if saving { SavingMarker(title: task.title) }
            TypedField(model: model, task: task, key: DraftKey(ref: ref, field: .title), label: TX("item.title"), reason: reason, style: .title, showsLabel: true)
            dueRow
            stateRow
            placeRows
            durationRow
            dayRows
            buttons
            TypedField(model: model, task: task, key: DraftKey(ref: ref, field: .description), label: TX("item.description"), reason: reason, style: .area, showsLabel: true)
            EntryList(model: model, task: task, ref: ref, reason: reason, kind: .subtasks)
            EntryList(model: model, task: task, ref: ref, reason: reason, kind: .links)
            EntryList(model: model, task: task, ref: ref, reason: reason, kind: .notes)
            if let added = task.added {
                Text(TX("item.added", ["date": model.formats.day(added)])).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
            }
        }
        .disabled(task.id == nil) // its id is on its way: nothing can be stored yet (US-38)
    }

    private var dueRow: some View {
        LabeledContent(TX("item.due")) {
            HStack {
                Button(task.due.map(model.formats.longDay) ?? TX("row.noDate")) { picksDate = true }
                    .writeControl(task.due.map { TX("row.date.aria", ["date": model.formats.day($0)]) } ?? TX("row.date.none.aria"), reason)
                    .accessibilityIdentifier("item.due")
                    .popover(isPresented: $picksDate) { DateChooser(model: model, due: task.due) { picksDate = false; model.setDue(task, $0) } }
                Button(TX("date.clear")) { model.setDue(task, nil) }.writeControl(TX("date.clear"), reason).disabled(task.due == nil)
            }
        }
    }

    private var stateRow: some View {
        Picker(TX("item.state"), selection: Binding(get: { task.state }, set: { model.setState(task, $0) })) {
            Text(TX("state.open")).tag(TaskState.open)
            Text(TX("state.inProgress")).tag(TaskState.inProgress)
            Text(TX("state.done")).tag(TaskState.done)
        }
        .pickerStyle(.segmented)
        .writeControl(TX("item.state"), reason)
        .accessibilityIdentifier("item.state")
    }

    @ViewBuilder private var placeRows: some View {
        Picker(TX("item.board"), selection: Binding(get: { task.boardId }, set: { model.moveTo(board: $0, task) })) {
            ForEach(model.shownBoards.filter { !model.isReadOnly(board: $0.id) || $0.id == task.boardId }, id: \.id) { Text($0.title).tag($0.id) }
            if !model.shownBoards.contains(where: { $0.id == task.boardId }) { Text(model.title(ofBoard: task.boardId)).tag(task.boardId) }
        }
        .writeControl(TX("item.board"), reason)
        .disabled(task.id == nil)
        .accessibilityIdentifier("item.board")
        let keys = model.settings.quadrants
        let current = task.quadrantKey.flatMap { k in keys.contains { $0.key == k } ? k : nil } ?? ""
        Picker(TX("item.quadrant"), selection: Binding(get: { current }, set: { model.moveTo(quadrant: $0.isEmpty ? nil : $0, task) })) {
            ForEach(keys, id: \.key) { Text($0.label).tag($0.key) }
            Text(TX("matrix.unsorted")).tag("")
        }
        .writeControl(TX("item.quadrant"), reason)
        .accessibilityIdentifier("item.quadrant")
    }

    private var durationRow: some View {
        DurationPicker(label: TX("item.duration"), minutes: task.durationMinutes, choose: { model.setDuration(task, $0) }, other: {
            minutes = task.durationMinutes.map(String.init) ?? ""
            minutesRefusal = nil
            asksMinutes = true
        })
        .writeControl(TX("item.duration"), reason)
        .accessibilityIdentifier("item.duration")
        .popover(isPresented: $asksMinutes) {
            MinutesEditor(text: $minutes, refusal: minutesRefusal) {
                guard let n = Int(minutes.trimmingCharacters(in: .whitespaces)), FieldRefusal.duration(n) == nil else {
                    minutesRefusal = TX("refuse.duration.range")
                    model.announce(TX("refuse.duration.range"))
                    return
                }
                asksMinutes = false
                model.setDuration(task, n)
            }
        }
    }

    /// Operator patch CR-15 (Barry, 23 Dec 2026): the task's slot on My day is changed from the task itself:
    /// start (date and time), length, the bell and the tomato. Every change is saved at once.
    @ViewBuilder private var dayRows: some View {
        if let id = task.id, let entry = model.dayEntry(of: id) {
            let title = task.title
            VStack(alignment: .leading, spacing: Token.space.m) {
                Text(TX("item.myDay")).font(Token.type.headline).accessibilityAddTraits(.isHeader)
                DatePicker(TX("editor.field.start"), selection: Binding(
                    get: { TimeMath.instant(entry.date, minute: entry.startMinute, in: model.zone) },
                    set: { d in model.moveEntry(entry, to: TimeMath.localDate(d, in: model.zone), start: TimeMath.minuteOfDay(d, in: model.zone), length: entry.lengthMinutes) }),
                    displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.stepperField).environment(\.timeZone, model.zone)
                    .writeControl(TX("editor.field.start"), reason)
                    .accessibilityIdentifier("item.day.start")
                LabeledContent(TX("editor.field.length")) {
                    Stepper(value: Binding(get: { entry.lengthMinutes }, set: { model.moveEntry(entry, to: entry.date, start: entry.startMinute, length: $0) }),
                            in: model.settings.minimumItemMinutes...1440, step: 5) {
                        Text(TX("duration.minutes", ["minutes": String(entry.lengthMinutes)]))
                    }
                    .writeControl(TX("editor.field.length"), reason)
                    .accessibilityIdentifier("item.day.length")
                }
                HStack(spacing: Token.space.l) {
                    BellControl(model: model, entry: entry, title: title)
                    ArmControl(model: model, entry: entry, title: title, compact: false, reason: reason)
                    Spacer()
                    Button(TX("dayMenu.takeOff")) { model.removeEntry(entry) }
                        .writeControl(TX("dayMenu.takeOff"), reason)
                        .accessibilityIdentifier("item.day.remove")
                }
            }
            .disabled(entry.done || model.isReadOnly(entry))
        }
    }

    @ViewBuilder private var buttons: some View {
        HStack {
            if task.id != nil, task.state != .done { // operator patch CR-10
                Button { model.focusNow(task) } label: { Label(TX("item.focusNow"), systemImage: Token.icon.pomodoro) }
                    .accessibilityIdentifier("item.focusNow")
            }
            if task.id.flatMap(model.dayEntry(of:)) == nil { // CR-15: once planned, the My day rows take over
                Button { model.sendToDay(task) } label: { Label(TX("item.sendToDay"), systemImage: Token.icon.sendToDay) }
                    .writeControl(TX("item.sendToDay"), reason)
                    .disabled(task.id == nil)
                    .accessibilityIdentifier("item.sendToDay")
            }
            if task.id != nil {
                SendToClaudeButton(model: model, task: task, reason: reason)
            }
        }
        if let error = model.handoffError[ref] { StateLine(icon: Token.icon.noticeError, tint: Token.color.noticeError, text: error, id: "handoff.error") }
    }
}

/// Hands the task to Claude Code; while that starts, the button says so and cannot be pressed (US-10 AC3).
struct SendToClaudeButton: View {
    let model: AppModel
    let task: TaskItem
    let reason: String?

    var body: some View {
        let text = TX(model.handoffBusy ? "item.sendToClaude.busy" : "item.sendToClaude")
        Button { model.handoff.send(task) } label: {
            HStack(spacing: Token.space.s) {
                // hidden: VoiceOver would take the spinner for the whole button, which then is no button any more
                if model.handoffBusy { ProgressView().controlSize(.mini).accessibilityHidden(true) }
                Label(text, systemImage: Token.icon.claude)
            }
        }
        .writeControl(text, reason)
        .disabled(model.handoffBusy)
        .accessibilityIdentifier("item.sendToClaude")
    }
}

struct MinutesEditor: View {
    @Binding var text: String
    let refusal: String?
    let submit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.m) {
            LabeledContent(TX("duration.otherField")) {
                TextField(TX("duration.otherField"), text: $text).labelsHidden().frame(width: Token.size.numberField).onSubmit(submit).accessibilityLabel(TX("duration.otherField"))
            }
            if let refusal { RefusalLine(text: refusal) }
            Button(TX("editor.set"), action: submit).keyboardShortcut(.defaultAction)
        }
        .padding(Token.space.l)
        .frame(width: Token.size.editorWidth)
    }
}

/// E9 of the item view and E4 of the capture box.
struct DurationPicker: View {
    let label: String
    let minutes: Int?
    let choose: (Int?) -> Void
    let other: () -> Void
    static let steps = [15, 30, 45, 60, 90, 120]

    var body: some View {
        Picker(label, selection: Binding(get: { minutes ?? 0 }, set: { $0 == -1 ? other() : choose($0 == 0 ? nil : $0) })) {
            Text(TX("duration.none")).tag(0)
            ForEach(Self.steps, id: \.self) { Text(TX("duration.minutes", ["minutes": String($0)])).tag($0) }
            if let minutes, !Self.steps.contains(minutes) { Text(TX("duration.minutes", ["minutes": String(minutes)])).tag(minutes) }
            Text(TX("duration.other")).tag(-1)
        }
    }
}

/// A field with its unsaved marker, its hint and its refusal line (E2, E3, E4, E14).
struct TypedField: View {
    enum Style { case title, line, area }
    let model: AppModel
    let task: TaskItem
    let key: DraftKey
    let label: String
    let reason: String?
    var style = Style.line
    var showsLabel = false
    @FocusState private var focused: Bool

    private var text: Binding<String> { Binding(get: { model.text(key, task) }, set: { model.type($0, into: key, task) }) }
    private var unsaved: Bool { model.drafts[key] != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.s) {
            if showsLabel { Text(label).font(Token.type.caption).foregroundStyle(Token.color.textSecondary).accessibilityHidden(true) }
            HStack(alignment: .firstTextBaseline, spacing: Token.space.m) {
                field
                if unsaved {
                    Marker(icon: Token.icon.unsaved, text: TX("common.unsaved"), label: TX(style == .area ? "common.unsaved.description.aria" : "common.unsaved.aria"))
                }
            }
            if let refusal = model.refusals[key] { RefusalLine(text: refusal) }
            if focused { Text(TX(style == .area ? "item.saveHint.description" : "item.saveHint")).font(Token.type.caption).foregroundStyle(Token.color.textSecondary) }
        }
        .onChange(of: focused) { _, now in if now { model.focusedDraft = key } else if model.focusedDraft == key, !unsaved { model.focusedDraft = nil } }
    }

    @ViewBuilder private var field: some View {
        if reason != nil {
            // read only, but the text can be selected and copied
            Text(text.wrappedValue).font(style == .title ? Token.type.title : Token.type.body).textSelection(.enabled).help(reason ?? "")
                .accessibilityLabel("\(label): \(text.wrappedValue). \(reason ?? "")")
        } else if style == .area {
            TextEditor(text: text).font(Token.type.body).frame(minHeight: Token.size.descriptionMin).focused($focused)
                .scrollContentBackground(.hidden)
                .background(Token.color.surface, in: RoundedRectangle(cornerRadius: Token.radius.chip))
                .overlay(RoundedRectangle(cornerRadius: Token.radius.chip).strokeBorder(Token.color.separator, lineWidth: Token.size.hairline))
                .accessibilityLabel(label)
                .accessibilityIdentifier("field.description")
        } else {
            TextField(label, text: text).font(style == .title ? Token.type.title : Token.type.body).textFieldStyle(.roundedBorder).focused($focused)
                .onSubmit { model.commit(key) }
                .accessibilityLabel(label)
                .accessibilityIdentifier("field.\(key.field)")
        }
    }
}

/// E10, E11 and E12: the entries, each edited in place, with a remove button and an add field.
struct EntryList: View {
    enum Kind { case subtasks, links, notes }
    let model: AppModel
    let task: TaskItem
    let ref: TaskRef
    let reason: String?
    let kind: Kind

    private var count: Int { kind == .subtasks ? task.subtasks.count : kind == .links ? task.links.count : task.notes.count }
    private var heading: String { TX(kind == .subtasks ? "item.subtasks" : kind == .links ? "item.links" : "item.notes") }
    private var addLabel: String { TX(kind == .subtasks ? "item.addSubtask" : kind == .links ? "item.addLink" : "item.addNote") }
    private var addField: DraftKey.Field { kind == .subtasks ? .newSubtask : kind == .links ? .newLink : .newNote }

    private func field(_ i: Int) -> DraftKey.Field { kind == .subtasks ? .subtask(i) : kind == .links ? .link(i) : .note(i) }
    private func text(_ i: Int) -> String { kind == .subtasks ? task.subtasks[i].text : kind == .links ? task.links[i] : task.notes[i] }

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.s) {
            Text(heading).font(Token.type.headline).accessibilityAddTraits(.isHeader)
            ForEach(0..<count, id: \.self) { i in
                HStack(alignment: .firstTextBaseline, spacing: Token.space.s) {
                    if kind == .subtasks { tick(i) }
                    TypedField(model: model, task: task, key: DraftKey(ref: ref, field: field(i)), label: text(i), reason: reason)
                    Button { remove(i) } label: { Image(systemName: Token.icon.remove).contentShape(Rectangle()) }
                        .buttonStyle(.plain)
                        .writeControl(TX(kind == .subtasks ? "item.removeSubtask" : kind == .links ? "item.removeLink" : "item.removeNote", ["text": text(i)]), reason)
                }
            }
            if reason == nil {
                HStack(alignment: .firstTextBaseline) {
                    Image(systemName: Token.icon.addQuick).foregroundStyle(Token.color.textSecondary).accessibilityHidden(true)
                    TypedField(model: model, task: task, key: DraftKey(ref: ref, field: addField), label: addLabel, reason: nil)
                }
            }
        }
    }

    private func tick(_ i: Int) -> some View {
        Toggle(isOn: Binding(get: { task.subtasks[i].done }, set: { on in
            var list = task.subtasks
            list[i].done = on
            model.setSubtasks(task, list)
        })) { EmptyView() }
            .toggleStyle(.checkbox)
            .writeControl(task.subtasks[i].text, reason)
            .accessibilityIdentifier("item.subtask")
    }

    private func remove(_ i: Int) {
        model.shiftDrafts(ref, removed: field(i))
        switch kind {
        case .subtasks: model.setSubtasks(task, task.subtasks.enumerated().filter { $0.offset != i }.map(\.element))
        case .links: model.setLinks(task, task.links.enumerated().filter { $0.offset != i }.map(\.element))
        case .notes: model.setNotes(task, task.notes.enumerated().filter { $0.offset != i }.map(\.element))
        }
    }
}
