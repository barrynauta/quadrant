import QuadrantCore
import SwiftUI

/// V4 My day: the timer, the calendar events, the planned tasks and the quick items of one day.
struct DayPage: View {
    @Environment(\.colorScheme) private var scheme
    let model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.m) {
            dateHeader
            timerPlace
            calendarLines
            allDay
            DayGrid(model: model)
            Button { model.editDay(.add) } label: { Label(TX("day.addQuick"), systemImage: Token.icon.addQuick) }
                .accessibilityIdentifier("day.addQuick")
                .popover(isPresented: editorShown(nil)) { DayEditorView(model: model) }
        }
        .padding(Token.space.l)
        .accessibilityElement(children: .contain).accessibilityIdentifier("day")
    }

    private func editorShown(_ id: String?) -> Binding<Bool> {
        Binding(get: { model.editor != nil && model.editor?.entryId == id && model.editor?.fromGrid != true }, set: { if !$0, model.editor?.entryId == id { model.editor = nil } })
    }

    private var dateHeader: some View {
        let formats = model.formats, before = model.dayDate.adding(days: -1), after = model.dayDate.adding(days: 1)
        return HStack {
            Button { model.go(to: before) } label: { Image(systemName: Token.icon.back) }.accessibilityLabel(TX("day.previous.aria", ["date": formats.longDay(before)]))
                .accessibilityIdentifier("day.previous")
            Spacer()
            Text(formats.longDay(model.dayDate)).font(Token.type.headline).accessibilityIdentifier("day.date")
            Spacer()
            Button(TX("day.today")) { model.go(to: model.today) }.disabled(model.dayDate == model.today)
            Button { model.go(to: after) } label: { Image(systemName: Token.icon.forward) }.accessibilityLabel(TX("day.next.aria", ["date": formats.longDay(after)]))
                .accessibilityIdentifier("day.next")
        }
        .buttonStyle(.borderless)
    }

    @ViewBuilder private var timerPlace: some View {
        switch model.timer {
        case .notInstalled: StateLine(icon: Token.icon.noticeWarning, tint: Token.color.noticeWarning, text: TX("day.stintMissing"), id: "day.stintMissing")
        case .active(let active): TimerStrip(model: model, timer: active)
        case .none, .unreadable: EmptyView()
        }
    }

    @ViewBuilder private var calendarLines: some View {
        if model.calendarState == .off { StateLine(icon: Token.icon.noticeInfo, tint: Token.color.noticeInfo, text: TX("day.calendarOff"), id: "day.calendarOff") }
        ForEach(model.goneCalendars, id: \.self) { name in
            HStack {
                StateLine(icon: Token.icon.noticeWarning, tint: Token.color.noticeWarning, text: TX("day.calendarGone", ["calendar": name]), id: "day.calendarGone")
                LinkButton(text: TX("common.openSettings")) { model.surfaces?.openSettings(.day) }
            }
        }
    }

    @ViewBuilder private var allDay: some View {
        let events = model.dayEvents.filter(\.allDay)
        if !events.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: Token.space.m) {
                Text(TX("day.allDay")).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
                VStack(alignment: .leading, spacing: Token.space.xs) {
                    ForEach(Array(events.enumerated()), id: \.offset) { _, e in
                        HStack { Text(e.title); if let c = e.calendar { Text(TX("day.event.calendar", ["calendar": c])).foregroundStyle(Token.color.textSecondary) } }
                            .font(Token.type.callout)
                            .accessibilityElement(children: .combine)
                    }
                }
                Spacer(minLength: Token.space.none)
            }
            .padding(Token.space.s)
            .background(Token.color.event.fill(scheme), in: RoundedRectangle(cornerRadius: Token.radius.chip))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("day.allDay")
        }
    }
}

/// P12: the running timer of Stint. No pause control (US-33 AC4).
struct TimerStrip: View {
    let model: AppModel
    let timer: TimerView.Active

    var body: some View {
        let minutes = String(timer.minutes(now: model.now))
        let phase = TX(timer.isBreak ? "timer.break" : "timer.focus")
        let task = timer.title.map { TX("timer.task", ["title": $0]) } ?? TX("timer.noTask")
        HStack(spacing: Token.space.l) {
            HStack(spacing: Token.space.l) {
                VStack(alignment: .leading, spacing: Token.space.xs) {
                    Text(phase).font(Token.type.headline)
                    Text(task).font(Token.type.callout).foregroundStyle(Token.color.textSecondary).lineLimit(1)
                }
                Spacer(minLength: Token.space.none)
                Text(timer.paused ? TX("timer.paused") : TX("timer.left", ["minutes": minutes])).font(timer.paused ? Token.type.callout : Token.type.timer)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(timer.paused ? "\(phase), \(TX("timer.paused")), \(task)" : TX("timer.aria", ["phase": phase, "minutes": minutes, "task": task]))
            .accessibilityAddTraits(.isStaticText)
            .accessibilityIdentifier("timer")
            Button { model.stopTimer() } label: { Label(TX("timer.stop"), systemImage: Token.icon.stop) }
                .accessibilityLabel(TX("timer.stop.aria"))
                .accessibilityIdentifier("timer.stop")
        }
        .padding(Token.space.m)
        .background(Token.color.surface, in: RoundedRectangle(cornerRadius: Token.radius.card))
        .overlay(RoundedRectangle(cornerRadius: Token.radius.card).strokeBorder(Token.color.armRunning, lineWidth: Token.size.hairline))
    }
}

/// One thing on the grid: an entry of the plan or an event.
struct DayItem: Identifiable {
    enum Kind { case entry(DayEntry), event(DayEvent) }
    let id: String
    let kind: Kind
    let start: Int
    let end: Int
    var overlaps = false
    var lane = 0
    var lanes = 1

    /// Entries and events by start; items that share a minute sit side by side.
    @MainActor static func list(_ model: AppModel) -> [DayItem] {
        let entries = model.dayEntries, events = model.dayEvents
        let flags = DayRules.overlapFlags(entries: entries, events: events)
        var items = zip(entries, flags.entries).map { e, o in DayItem(id: e.entryId, kind: .entry(e), start: e.startMinute, end: DayRules.shownEnd(e), overlaps: o) }
        for (n, (e, o)) in zip(events, flags.events).enumerated() where !e.allDay {
            guard let s = e.startMinute, let en = e.endMinute else { continue }
            items.append(DayItem(id: "event\(n)", kind: .event(e), start: s, end: max(s + 1, en), overlaps: o || overlapsEvent(e, n, events)))
        }
        return laned(items.sorted { ($0.start, $0.end, $0.id) < ($1.start, $1.end, $1.id) })
    }

    static func overlapsEvent(_ e: DayEvent, _ n: Int, _ events: [DayEvent]) -> Bool {
        guard let s = e.startMinute, let en = e.endMinute else { return false }
        return events.enumerated().contains { i, o in
            i != n && !o.allDay && o.startMinute.map { os in o.endMinute.map { DayRules.overlaps((s, en), (os, $0)) } ?? false } ?? false
        }
    }

    static func laned(_ sorted: [DayItem]) -> [DayItem] {
        var items = sorted, group: [Int] = [], groupEnd = -1
        func close() {
            let lanes = (group.map { items[$0].lane }.max() ?? 0) + 1
            for i in group { items[i].lanes = lanes }
            group = []
        }
        for i in items.indices {
            if items[i].start >= groupEnd { close() }
            let taken = Set(group.filter { items[$0].end > items[i].start }.map { items[$0].lane })
            items[i].lane = (0...).first { !taken.contains($0) } ?? 0
            group.append(i)
            groupEnd = max(groupEnd, items[i].end)
        }
        close()
        return items
    }
}

struct DayGrid: View {
    let model: AppModel
    @Environment(\.colorScheme) private var scheme
    /// Operator patch CR-08: the stretch being dragged on the timeline, in minutes (from, to).
    @State private var picking: (Int, Int)?
    static func y(_ minute: Int) -> CGFloat { CGFloat(minute) / 60 * Token.size.hour }

    var body: some View {
        let items = DayItem.list(model)
        ScrollViewReader { reader in
            ScrollView {
                HStack(alignment: .top, spacing: Token.space.m) {
                    hours
                    GeometryReader { space in
                        ZStack(alignment: .topLeading) {
                            lines
                                .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .local)
                                    .onChanged { d in picking = (Self.minute(d.startLocation.y), Self.minute(d.location.y)) }
                                    .onEnded { d in
                                        let step = model.settings.snapMinutes
                                        let a = Self.minute(d.startLocation.y), b = Self.minute(d.location.y)
                                        picking = nil
                                        if abs(d.translation.height) < 4 {
                                            model.addOnGrid(start: Self.floorStep(a, step), length: model.settings.defaultBlockMinutes)
                                        } else {
                                            let from = Self.floorStep(min(a, b), step), to = min(1440, Self.floorStep(max(a, b), step) + step)
                                            model.addOnGrid(start: from, length: to - from)
                                        }
                                    })
                            selection(width: space.size.width)
                            ForEach(items) { DayBlock(model: model, item: $0, width: space.size.width) }
                            if model.dayDate == model.today { nowLine }
                        }
                    }
                }
                .frame(height: Token.size.hour * 24)
                .padding(.top, Token.space.m)
            }
            .onAppear { reader.scrollTo(startHour(items), anchor: .top) }
            .onChange(of: model.dayDate) { reader.scrollTo(startHour(DayItem.list(model)), anchor: .top) }
        }

        .accessibilityElement(children: .contain).accessibilityIdentifier("day.grid")
    }

    /// The hour before now today, else the hour of the first item.
    private func startHour(_ items: [DayItem]) -> Int {
        let minute = model.dayDate == model.today ? model.seams.clock.minuteNow : (items.first?.start ?? 540)
        return max(0, minute / 60 - 1)
    }

    private var hours: some View {
        VStack(alignment: .trailing, spacing: Token.space.none) {
            ForEach(0..<24, id: \.self) { h in
                Text(model.formats.time(minute: h * 60)).font(Token.type.caption2).foregroundStyle(Token.color.textSecondary)
                    .frame(width: Token.size.hourLabel, height: Token.size.hour, alignment: .topTrailing).id(h)
            }
        }
        .accessibilityHidden(true)
    }

    private var lines: some View {
        VStack(spacing: Token.space.none) {
            ForEach(0..<24, id: \.self) { h in
                Rectangle().fill(Token.color.separator).frame(height: Token.size.hairline).frame(maxWidth: .infinity)
                    .frame(height: Token.size.hour, alignment: .top)
                    .contentShape(Rectangle())
                    .dropDestination(for: String.self) { items, location in
                        guard let task = DragText.task(items.first, in: model) else { return false }
                        model.sendToDay(task, on: model.dayDate, at: Self.minute(hour: h, y: location.y, step: model.settings.snapMinutes))
                        return true
                    }
                    .accessibilityElement()
                    .accessibilityLabel(Self.hourLabel(h))
                    .accessibilityIdentifier("day.hour.\(h)")
            }
        }
    }

    /// Operator patch CR-08: the dragged stretch, then the new item while its editor is open (the editor shows beside it).
    @ViewBuilder private func selection(width: CGFloat) -> some View {
        let step = model.settings.snapMinutes
        let range: (Int, Int)? = picking.map { (a, b) in (Self.floorStep(min(a, b), step), min(1440, Self.floorStep(max(a, b), step) + step)) }
            ?? model.editor.flatMap { $0.fromGrid ? ($0.start, $0.start + $0.length) : nil }
        if let (from, to) = range {
            RoundedRectangle(cornerRadius: Token.radius.chip)
                .fill(Token.color.quickBlock.fill(scheme))
                .overlay(RoundedRectangle(cornerRadius: Token.radius.chip).stroke(Token.color.quickBlock.edge, style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
                .overlay(alignment: .topLeading) {
                    Text(model.formats.time(minute: from) + " to " + model.formats.time(minute: to)).font(Token.type.caption).padding(Token.space.xs)
                }
                .frame(width: width, height: max(Self.y(to - from), 12))
                .allowsHitTesting(model.editor?.fromGrid == true)
                // the popover before the offset, as in DayBlock: an offset does not move the anchor (CR-08 fix)
                .popover(isPresented: Binding(get: { model.editor?.fromGrid == true }, set: { if !$0, model.editor?.fromGrid == true { model.editor = nil } }),
                         arrowEdge: .leading) { DayEditorView(model: model) }
                .offset(y: Self.y(from))
                .accessibilityHidden(true)
        }
    }

    static func minute(_ y: CGFloat) -> Int { min(1439, max(0, Int(y / Token.size.hour * 60))) }
    static func floorStep(_ minute: Int, _ step: Int) -> Int { min(1440 - step, minute / step * step) }

    /// Always the 24 hour form, whatever the times on screen look like (FD23).
    static func hourLabel(_ hour: Int) -> String { String(format: "%02d:00", hour) }

    /// The slot start of a drop in an hour row.
    static func minute(hour: Int, y: CGFloat, step: Int) -> Int {
        DayPlanner.snapped(hour * 60 + Int(y / Token.size.hour * 60), step: step)
    }

    private var nowLine: some View {
        Rectangle().fill(Token.color.nowLine).frame(height: Token.size.hairline).offset(y: Self.y(TimeMath.minuteOfDay(model.now, in: model.zone)))
            .allowsHitTesting(false).accessibilityHidden(true)
    }
}

/// E8, E9 and E12: one block; tasks and quick items move by drag and resize at the bottom edge (E15).
struct DayBlock: View {
    let model: AppModel
    let item: DayItem
    let width: CGFloat
    @State private var moved: CGFloat = 0
    @State private var grown: CGFloat = 0
    @Environment(\.colorScheme) private var scheme

    private var entry: DayEntry? { if case .entry(let e) = item.kind { return e }; return nil }
    private var isTask: Bool { entry?.kind == .task }
    /// One line only: a low block, or a narrow one beside another, where the overlap mark must stay visible.
    private var short: Bool { item.end - item.start < 30 || item.lanes > 1 }
    private var cut: Bool { entry.map { $0.endMinute > 1440 } ?? false }
    private var reason: String? { entry.flatMap { e in model.isReadOnly(e) ? model.boardOf(e).flatMap(model.readOnlyReason) : nil } }
    private var saving: Bool { entry.map { model.savingEntries.contains($0.entryId) } ?? false }
    private var block: Token.Block { entry == nil ? Token.color.event : isTask ? Token.color.taskBlock : Token.color.quickBlock }
    private var title: String {
        switch item.kind {
        case .entry(let e): return model.title(of: e)
        case .event(let e): return e.title
        }
    }
    private var times: [String: String] { ["start": model.formats.time(minute: item.start), "end": model.formats.time(minute: item.end)] }

    private var label: String {
        var parts: [String]
        switch item.kind {
        case .event(let e): parts = [TX("day.event.aria", times.merging(["title": title, "calendar": e.calendar ?? ""]) { a, _ in a }).replacingOccurrences(of: ", ,", with: ",")]
        case .entry(let e) where e.kind == .quick: parts = [TX("day.quick.aria", times.merging(["title": title]) { a, _ in a }), ArmControl.word(e.arm)]
        case .entry(let e):
            parts = [title, model.boardOf(e).map(model.title(ofBoard:)) ?? "", TX("day.entry.time", times)]
            parts.append(e.done ? TX("day.entry.done") : ArmControl.word(e.arm))
        }
        if item.overlaps { parts.append(TX("day.overlap.aria")) }
        if saving { parts.append(TX("common.saving")) }
        if let reason { parts.append(reason) }
        return parts.filter { !$0.isEmpty }.joined(separator: ", ")
    }

    var body: some View {
        let lane = max(0, width / CGFloat(item.lanes))
        let height = max(Token.size.blockMin, DayGrid.y(item.end - item.start) + grown)
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: Token.radius.row).fill(Token.color.background)
            RoundedRectangle(cornerRadius: Token.radius.row).fill(block.fill(scheme))
            RoundedRectangle(cornerRadius: Token.radius.row)
                .strokeBorder(item.overlaps ? Token.color.overlap : block.edge, style: StrokeStyle(lineWidth: Token.size.hairline, dash: cut ? [Token.space.s] : []))
            content.padding(.horizontal, Token.space.m).padding(.vertical, item.end - item.start < 45 ? Token.space.xs : Token.space.s)
        }
        .frame(width: max(0, lane - Token.space.xs), height: height, alignment: .topLeading)
        .clipped()
        .overlay(alignment: .bottom) { if entry != nil, reason == nil { edge } }
        .contentShape(Rectangle())
        .contextMenu { if let entry { menu(entry) } }
        .help([title, TX("day.entry.time", times), entry.flatMap { !$0.done ? ArmControl.word($0.arm) : nil }].compactMap(\.self).joined(separator: ", "))
        .popover(isPresented: Binding(get: { entry != nil && model.editor?.entryId == entry?.entryId }, set: { if !$0 { model.editor = nil } })) { DayEditorView(model: model) }
        .offset(x: CGFloat(item.lane) * lane, y: DayGrid.y(item.start) + moved)
        .gesture(move, including: entry != nil && reason == nil ? .all : .subviews)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("day.block")
        .accessibilitySortPriority(Double(1440 - item.start))
    }

    private var content: some View {
        HStack(alignment: .top, spacing: Token.space.s) {
            Button {
                if isTask, let id = entry?.taskId, entry?.done == false { model.open(TaskRef(id: id)) }
                else if let e = entry, e.kind == .quick { model.editDay(.rename, e) } // operator patch CR-09: open the quick item
            } label: {
                lines {
                    HStack(spacing: Token.space.s) {
                        if entry?.done == true { Image(systemName: Token.icon.done).foregroundStyle(Token.color.armRunning) }
                        Text(title).font(Token.type.callout).foregroundStyle(Token.color.textPrimary).lineLimit(1)
                        if short, item.overlaps { Image(systemName: Token.icon.overlap).foregroundStyle(Token.color.overlap).font(Token.type.caption) }
                    }
                    if !short { secondLine }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .contextMenu { if let entry { menu(entry) } } // on the button too, so "show menu" of assistive tools works on it
            .accessibilityLabel(label)
            .accessibilityIdentifier("day.open")
            if let entry, !entry.done {
                BellControl(model: model, entry: entry, title: title)
                ArmControl(model: model, entry: entry, title: title, compact: short, reason: reason)
            }
        }
    }

    /// Two lines when the block is high enough, else one.
    private func lines(@ViewBuilder _ content: () -> some View) -> some View {
        let layout = item.end - item.start >= 45 ? AnyLayout(VStackLayout(alignment: .leading, spacing: Token.space.xs)) : AnyLayout(HStackLayout(spacing: Token.space.m))
        return layout { content() }
    }

    private var secondLine: some View {
        HStack(spacing: Token.space.m) {
            if case .event(let e) = item.kind, let c = e.calendar { Text(TX("day.event.calendar", ["calendar": c])) }
            if let entry, isTask, let board = model.boardOf(entry) { Text(TX("day.entry.board", ["board": model.title(ofBoard: board)])).lineLimit(1) }
            Text(TX("day.entry.time", times)).fixedSize()
            if entry?.done == true { Text(TX("day.entry.done")) }
            if item.overlaps { Marker(icon: Token.icon.overlap, text: TX("day.overlap"), tint: Token.color.overlap, label: TX("day.overlap.aria")) }
            if saving { SavingMarker(title: title) }
        }
        .font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
    }

    private var edge: some View {
        Color.clear.frame(height: Token.size.resizeEdge).contentShape(Rectangle())
            .pointerStyle(.frameResize(position: .bottom))
            .highPriorityGesture(DragGesture(minimumDistance: 2, coordinateSpace: .global).onChanged { grown = $0.translation.height }.onEnded { drag in
                grown = 0
                guard let entry else { return }
                let end = entry.endMinute + Int((drag.translation.height / Token.size.hour * 60).rounded())
                let length = DayPlanner.resized(start: entry.startMinute, end: end, step: model.settings.snapMinutes, minimum: model.settings.minimumItemMinutes)
                model.moveEntry(entry, to: entry.date, start: entry.startMinute, length: length)
            })
            .accessibilityHidden(true)
    }

    private var move: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .global).onChanged { moved = $0.translation.height }.onEnded { drag in
            moved = 0
            guard let entry else { return }
            let start = DayPlanner.snapped(entry.startMinute + Int((drag.translation.height / Token.size.hour * 60).rounded()), step: model.settings.snapMinutes)
            model.moveEntry(entry, to: entry.date, start: start, length: entry.lengthMinutes)
        }
    }

    /// E14: everything a drag or a click does, for the keyboard and VoiceOver.
    @ViewBuilder private func menu(_ entry: DayEntry) -> some View {
        if entry.kind == .task {
            if let id = entry.taskId, !entry.done { Button(TX("dayMenu.open")) { model.open(TaskRef(id: id)) } }
            if let id = entry.taskId, !entry.done, let task = model.storedTask(TaskRef(id: id)) { // operator patch CR-10
                Button(TX("rowMenu.focusNow")) { model.focusNow(task) }
            }
            Group {
                switch entry.done ? nil : entry.arm {
                case .unarmed: Button(TX("dayMenu.arm")) { model.toggleArm(entry) }
                case .armed, .waiting: Button(TX("dayMenu.disarm")) { model.toggleArm(entry) }
                case .missed, .ended: Button(TX("dayMenu.armAgain")) { model.toggleArm(entry) }
                default: EmptyView()
                }
                planItems(entry)
                Button(TX("dayMenu.takeOff")) { model.removeEntry(entry) }
            }
            .disabled(reason != nil)
        } else {
            switch entry.arm { // CR-12: quick items arm too
            case .unarmed: Button(TX("dayMenu.arm")) { model.toggleArm(entry) }
            case .armed, .waiting: Button(TX("dayMenu.disarm")) { model.toggleArm(entry) }
            case .missed, .ended: Button(TX("dayMenu.armAgain")) { model.toggleArm(entry) }
            default: EmptyView()
            }
            planItems(entry)
            Button(TX("dayMenu.renameQuick")) { model.editDay(.rename, entry) }
            Button(TX("dayMenu.removeQuick")) { model.removeEntry(entry) }
        }
    }

    @ViewBuilder private func planItems(_ entry: DayEntry) -> some View {
        Button(TX("dayMenu.moveTo")) { model.editDay(.move, entry) }
        Button(TX("dayMenu.resize")) { model.editDay(.resize, entry) }
    }
}

/// E10: the tomato. One icon and one word per arm state; the icon alone on a short block.
/// Operator patch CR-13: a notification at the item's start and end, ticked like arming.
struct BellControl: View {
    let model: AppModel
    let entry: DayEntry
    let title: String

    var body: some View {
        Button { model.toggleBell(entry) } label: {
            Image(systemName: entry.bell ? Token.icon.bellOn : Token.icon.bell)
                .foregroundStyle(entry.bell ? Token.color.armArmed : Token.color.armUnarmed)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(TX("bell.help"))
        .accessibilityLabel(TX(entry.bell ? "bell.on.aria" : "bell.off.aria", ["title": title]))
        .accessibilityIdentifier("bell")
    }
}

struct ArmControl: View {
    let model: AppModel
    let entry: DayEntry
    let title: String
    let compact: Bool
    let reason: String?

    static func word(_ arm: ArmState) -> String { TX("arm.\(arm.rawValue)") }

    private var icon: TomatoIcon {
        switch entry.arm {
        case .unarmed: return TomatoIcon(filled: false, badge: .none, tint: Token.color.armUnarmed)
        case .armed: return TomatoIcon(filled: true, badge: .none, tint: Token.color.armArmed)
        case .requested: return TomatoIcon(filled: true, badge: .ellipsis, tint: Token.color.armArmed)
        case .waiting: return TomatoIcon(filled: true, badge: .hourglass, tint: Token.color.armWaiting)
        case .running: return TomatoIcon(filled: true, badge: .play, tint: Token.color.armRunning)
        case .missed: return TomatoIcon(filled: false, badge: .slash, tint: Token.color.armMissed)
        case .ended: return TomatoIcon(filled: false, badge: .checkmark, tint: Token.color.armMissed)
        }
    }

    var body: some View {
        Button { model.toggleArm(entry) } label: {
            HStack(spacing: Token.space.s) {
                icon
                if !compact { Text(Self.word(entry.arm)).font(Token.type.caption).foregroundStyle(Token.color.textPrimary).fixedSize() }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .writeControl(TX("arm.\(entry.arm.rawValue).aria", ["title": title]), reason)
        .accessibilityIdentifier("arm")
    }
}

/// SF7: the fields the action needs, and one button.
struct DayEditorView: View {
    let model: AppModel
    @FocusState private var focused: Bool

    private func bind<T>(_ path: WritableKeyPath<DayEditor, T>, _ fallback: T) -> Binding<T> {
        Binding(get: { model.editor?[keyPath: path] ?? fallback }, set: { model.editor?[keyPath: path] = $0 })
    }

    private var start: Binding<Date> {
        Binding(get: { TimeMath.instant(model.editor?.date ?? model.today, minute: model.editor?.start ?? 0, in: model.zone) }, set: { date in
            model.editor?.start = TimeMath.minuteOfDay(date, in: model.zone)
            model.editor?.date = TimeMath.localDate(date, in: model.zone)
        })
    }

    var body: some View {
        if let e = model.editor {
            let (heading, action) = names(e.kind)
            VStack(alignment: .leading, spacing: Token.space.l) {
                Text(TX(heading)).font(Token.type.headline).accessibilityAddTraits(.isHeader)
                if e.kind == .add || e.kind == .rename {
                    TextField(TX("editor.field.title"), text: bind(\.title, "")).focused($focused).onSubmit { model.submitEditor() }
                        .accessibilityLabel(TX("editor.field.title")).accessibilityIdentifier("editor.title")
                    // operator patch CR-09: details of a quick item
                    VStack(alignment: .leading, spacing: Token.space.xs) {
                        Text(TX("editor.field.notes")).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
                        TextEditor(text: bind(\.notes, "")).font(Token.type.callout).frame(minHeight: 80)
                            .scrollContentBackground(.hidden).padding(Token.space.xs)
                            .background(Token.color.background, in: RoundedRectangle(cornerRadius: Token.radius.chip))
                            .accessibilityLabel(TX("editor.field.notes")).accessibilityIdentifier("editor.notes")
                    }
                }
                // operator patch CR-16: an opened quick item also changes its start and length
                if e.kind == .add || e.kind == .move || e.kind == .rename {
                    DatePicker(TX("editor.field.start"), selection: start, displayedComponents: e.kind == .move ? [.date, .hourAndMinute] : [.hourAndMinute]) // CR-17: an opened quick item keeps its day
                        .datePickerStyle(.stepperField).environment(\.timeZone, model.zone).accessibilityIdentifier("editor.start")
                }
                if e.kind == .add || e.kind == .resize || e.kind == .rename {
                    LabeledContent(TX("editor.field.length")) {
                        HStack {
                            TextField(TX("editor.field.length"), value: bind(\.length, 30), format: .number).labelsHidden().frame(width: Token.size.numberField)
                                .accessibilityLabel(TX("editor.field.length")).accessibilityIdentifier("editor.length")
                            Stepper(TX("editor.field.length"), value: bind(\.length, 30), in: model.settings.minimumItemMinutes...1440, step: 5).labelsHidden()
                            Text(TX("duration.minutes", ["minutes": String(e.length)])).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
                        }
                    }
                }
                if let refusal = e.refusal { RefusalLine(text: refusal) }
                HStack {
                    if e.saving { SavingMarker() }
                    Spacer()
                    Button(TX(action)) { model.submitEditor() }.keyboardShortcut(.defaultAction).disabled(e.saving).accessibilityIdentifier("editor.submit")
                }
            }
            .padding(Token.space.l)
            .frame(width: Token.size.editorWidth)
            .onAppear { focused = true }
        }
    }

    private func names(_ kind: DayEditor.Kind) -> (String, String) {
        switch kind {
        case .add: return ("editor.quick.title", "editor.add")
        case .rename: return ("editor.rename.title", "editor.save")
        case .move: return ("editor.move.title", "editor.move")
        case .resize: return ("editor.resize.title", "editor.set")
        }
    }
}
