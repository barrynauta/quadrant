import AppKit
import QuadrantCore
import SwiftUI

enum HorizonChoice {
    static let all: [(String, Int?)] = [("horizon.week", 7), ("horizon.month", 30), ("horizon.quarter", 90), ("horizon.all", nil)]
    static func name(_ h: Horizon) -> String { TX(all.first { $0.1 == h.days }?.0 ?? "horizon.all") }
}

/// SF3: every setting, applied at once.
struct SettingsPage: View {
    let model: AppModel

    var body: some View {
        TabView(selection: Binding(get: { model.settingsTab }, set: { model.settingsTab = $0 })) {
            tab(.general, Token.icon.general) { GeneralTab(model: model) }
            tab(.boards, Token.icon.boards) { BoardsTab(model: model) }
            tab(.quadrants, Token.icon.menubar) { QuadrantsTab(model: model) }
            tab(.home, Token.icon.home) { HomeTab(model: model) }
            tab(.day, Token.icon.onDay) { DayTab(model: model) }
            tab(.capture, Token.icon.capture) { CaptureTab(model: model) }
        }
        .frame(width: Token.size.settings.width, height: Token.size.settings.height)
        .accessibilityElement(children: .contain).accessibilityIdentifier("settings")
    }

    private func tab(_ id: SettingsTab, _ icon: String, @ViewBuilder _ content: () -> some View) -> some View {
        // a control keeps the value it was given until it is drawn again: after a failed save the
        // tab is made anew, so every control shows the stored value (US-19 AC18)
        Form { content() }.formStyle(.grouped).id(model.settingsReverted)
            .tabItem { Label(TX("settings.tab.\(id.rawValue)"), systemImage: icon) }.tag(id)
    }
}

/// E28 and E29 under a row: why a value was refused, or that it was not saved.
struct RowState: View {
    let model: AppModel
    let row: String

    var body: some View {
        if let refusal = model.settingRefusals[row] { RefusalLine(text: refusal) }
        if let failure = model.failureText(row) {
            HStack { RefusalLine(text: failure); Button(TX("common.retry")) { model.retrySetting(row) } }
        }
    }
}

/// A number with its stepper, its unit and its range.
struct NumberRow: View {
    let model: AppModel
    let label: String
    let setting: NumberSetting
    let value: Int
    let unit: (Int) -> String
    var step = 1
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.s) {
            LabeledContent(label) {
                HStack(spacing: Token.space.s) {
                    TextField(label, text: $text).labelsHidden().multilineTextAlignment(.trailing).frame(width: Token.size.numberField).focused($focused)
                        .onSubmit(commit).accessibilityLabel(label).accessibilityIdentifier("setting.\(setting.key)")
                    Stepper(label, value: Binding(get: { value }, set: { model.setNumber(setting, $0, label: label) }), step: step).labelsHidden()
                    Text(unit(value)).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
                    Text(TX("settings.range", ["min": String(setting.range.lowerBound), "max": String(setting.range.upperBound)]))
                        .font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
                }
            }
            RowState(model: model, row: setting.key)
        }
        .onAppear { text = String(value) }
        .onChange(of: value) { text = String(value) }
        .onChange(of: focused) { if !focused { commit() } }
        .onChange(of: model.settingRefusals[setting.key]) { _, refused in if refused != nil { text = String(value) } }
    }

    private func commit() {
        guard text != String(value) else { return }
        model.setNumber(setting, Int(text.trimmingCharacters(in: .whitespaces)), label: label)
        text = String(value)
    }
}

private func minutes(_ n: Int) -> String { TX("settings.minutes", ["minutes": String(n)]) }

struct GeneralTab: View {
    let model: AppModel

    var body: some View {
        let s = model.settings
        Picker(TX("settings.theme"), selection: Binding(get: { s.theme }, set: { model.set("theme", $0.rawValue, label: TX("settings.theme")) })) {
            ForEach(ThemeChoice.allCases, id: \.self) { Text(TX("settings.theme.\($0.rawValue)")).tag($0) }
        }
        .pickerStyle(.segmented)
        RowState(model: model, row: "theme")
        Toggle(TX("settings.loginItem"), isOn: Binding(get: { model.loginItem }, set: { model.setLoginItem($0) })).toggleStyle(.checkbox)
        RowState(model: model, row: "loginItem")
        Picker(TX("settings.horizon"), selection: Binding(get: { s.horizon.days ?? 0 }, set: { days in
            model.showAllDates = false
            model.set("horizon", Settings.horizonText(Horizon(days: days == 0 ? nil : days)), label: TX("settings.horizon"))
        })) {
            ForEach(HorizonChoice.all, id: \.0) { Text(TX($0.0)).tag($0.1 ?? 0) }
        }
        RowState(model: model, row: "horizon")
        NumberRow(model: model, label: TX("settings.restoreWindow"), setting: .restoreWindow, value: s.restoreWindowHours, unit: {
            TX($0 == 1 ? "settings.restoreWindow.unit.one" : "settings.restoreWindow.unit.other", ["hours": String($0)])
        })
        NumberRow(model: model, label: TX("settings.poll"), setting: .poll, value: s.pollIntervalSeconds, unit: { TX("settings.poll.unit", ["seconds": String($0)]) }, step: 15)
    }
}

struct BoardsTab: View {
    let model: AppModel
    @State private var newBoard = ""

    private func path(_ label: String, _ value: String, _ row: String, _ action: @escaping () async -> Void) -> some View {
        VStack(alignment: .leading, spacing: Token.space.s) {
            LabeledContent(TX(label)) {
                HStack {
                    Text(value).lineLimit(1).truncationMode(.middle).foregroundStyle(Token.color.textSecondary).textSelection(.enabled).help(value)
                    Button(TX("settings.folder.choose")) { Task { await action() } }.accessibilityLabel("\(TX(label)): \(TX("settings.folder.choose"))").accessibilityIdentifier("choose.\(row)")
                }
            }
            if row != "folder" { RowState(model: model, row: row) }
        }
    }

    var body: some View {
        let s = model.settings
        Picker(TX("settings.backend"), selection: Binding(get: { s.backend }, set: { kind in if let kind { Task { await model.chooseBackend(kind) } } })) {
            Text(TX("settings.backend.kb")).tag(BackendKind?.some(.kb))
            Text(TX("settings.backend.folder")).tag(BackendKind?.some(.folder))
        }
        .pickerStyle(.radioGroup)
        RowState(model: model, row: "backend")
        path("settings.folder", s.folder ?? "", "folder") { await model.chooseFolder(for: s.backend ?? .kb) }
        if s.backend == .kb { path("settings.kbCommand", s.kbWriteCommand ?? "", "kbWriteCommand") { await model.chooseCommand("kbWriteCommand") } }
        path("settings.stintCommand", s.stintCommand, "stintCommand") { await model.chooseCommand("stintCommand") }
        path("settings.handoffFolder", s.handoffStart, "handoffFolder") { await model.chooseHandoffFolder() } // operator patch, 23 Dec 2026
        Section(TX("settings.boards.shown")) {
            ForEach(model.boards, id: \.id) { board in
                HStack(spacing: Token.space.m) {
                    Toggle(board.title, isOn: Binding(get: { !model.isHidden(board) }, set: { model.setShown(board, $0) })).toggleStyle(.checkbox)
                    Spacer(minLength: Token.space.none)
                    delete(board)
                }
                RowState(model: model, row: "board:\(board.id)")
            }
            HStack {
                TextField(TX("settings.boards.new"), text: $newBoard, prompt: Text(TX("settings.boards.new"))).labelsHidden().onSubmit(add)
                    .accessibilityLabel(TX("settings.boards.new")).accessibilityIdentifier("boards.new")
                Button(TX("settings.boards.add"), action: add).disabled(BoardAdmin.clean(newBoard).isEmpty || model.boardChange != nil)
                    .accessibilityIdentifier("boards.add")
            }
            RowState(model: model, row: AppModel.newBoardRow)
        }
    }
}

extension BoardsTab {
    /// The button says why it cannot be used: "3 open to-dos left".
    private func delete(_ board: Board) -> some View {
        let blocked = model.deleteBlocked(board), label = TX("settings.boards.delete", ["board": board.title])
        return HStack(spacing: Token.space.s) {
            if let blocked { Text(blocked).font(Token.type.caption).foregroundStyle(Token.color.textSecondary).accessibilityHidden(true) }
            Button { Task { await model.deleteBoard(board) } } label: { Image(systemName: Token.icon.remove) }.buttonStyle(.plain)
                .disabled(blocked != nil)
                .accessibilityLabel(blocked.map { "\(label): \($0)" } ?? label).help(blocked ?? label)
                .accessibilityIdentifier("board.delete.\(board.id)")
        }
    }

    private func add() {
        let title = newBoard
        Task { if await model.addBoard(title), newBoard == title { newBoard = "" } }
    }
}

struct QuadrantsTab: View {
    let model: AppModel
    @State private var newLabel = ""

    var body: some View {
        let s = model.settings
        ForEach(s.quadrants, id: \.key) { QuadrantRow(model: model, quadrant: $0) }
        HStack {
            TextField(TX("settings.quadrants.label"), text: $newLabel).labelsHidden().onSubmit(add).accessibilityLabel(TX("settings.quadrants.add") + ": " + TX("settings.quadrants.label"))
                .accessibilityIdentifier("quadrants.new")
            Button(TX("settings.quadrants.add"), action: add)
        }
        RowState(model: model, row: "quadrants")
        Picker(TX("settings.quadrants.columns"), selection: Binding(get: { s.matrixColumns }, set: { model.set("matrixColumns", $0, label: TX("settings.quadrants.columns")) })) {
            ForEach(1...3, id: \.self) { Text(String($0)).tag($0) }
        }
        RowState(model: model, row: "matrixColumns")
    }

    private func add() {
        let count = model.settings.quadrants.count
        model.addQuadrant(newLabel)
        if count < 6, (1...30).contains(newLabel.count) { newLabel = "" }
    }
}

struct QuadrantRow: View {
    let model: AppModel
    let quadrant: Quadrant
    @State private var label = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.s) {
            HStack(spacing: Token.space.m) {
                TextField(TX("settings.quadrants.label"), text: $label).labelsHidden().focused($focused).onSubmit(commit)
                    .accessibilityLabel("\(TX("settings.quadrants.label")): \(quadrant.label)").accessibilityIdentifier("quadrant.label.\(quadrant.key)")
                Text(quadrant.key).font(Token.type.caption).foregroundStyle(Token.color.textSecondary).accessibilityLabel("\(TX("settings.quadrants.key")) \(quadrant.key)")
                Toggle(TX("settings.quadrants.onHome"), isOn: Binding(get: { quadrant.onHome }, set: { model.setOnHome(quadrant.key, $0) })).toggleStyle(.checkbox)
                    .accessibilityLabel("\(TX("settings.quadrants.onHome")): \(quadrant.label)")
                Button { model.removeQuadrant(quadrant.key) } label: { Image(systemName: Token.icon.remove) }.buttonStyle(.plain)
                    .disabled(model.settings.quadrants.count == 1)
                    .accessibilityLabel("\(TX("settings.quadrants.remove")): \(quadrant.label)").help(TX("settings.quadrants.remove"))
            }
            RowState(model: model, row: "quadrant:\(quadrant.key)")
        }
        .onAppear { label = quadrant.label }
        .onChange(of: quadrant.label) { label = quadrant.label }
        .onChange(of: focused) { if !focused { commit() } }
    }

    private func commit() {
        guard label != quadrant.label else { return }
        model.renameQuadrant(quadrant.key, label)
        if !(1...30).contains(label.count) { label = quadrant.label }
    }
}

struct HomeTab: View {
    let model: AppModel
    @State private var place = ""

    var body: some View {
        let s = model.settings
        TextField(TX("settings.weatherPlace"), text: $place).onSubmit { Task { await model.setPlace(place); place = model.settings.weatherPlace.name } }
            .accessibilityLabel(TX("settings.weatherPlace")).accessibilityIdentifier("setting.weatherPlace")
            .onAppear { place = s.weatherPlace.name }
        RowState(model: model, row: "weatherPlace")
        Picker(TX("settings.photoSource"), selection: Binding(get: { s.photoSource }, set: { source in Task { await model.choosePhotoSource(source) } })) {
            ForEach(PhotoSource.allCases, id: \.self) { Text(TX("settings.photoSource.\($0.rawValue)")).tag($0) }
        }
        .pickerStyle(.radioGroup)
        RowState(model: model, row: "photoSource")
        if s.photoSource == .photos { // CR-14: the album only matters for Photos
        Picker(TX("settings.album"), selection: Binding(get: { s.photoAlbum ?? "" }, set: { name in if !name.isEmpty { Task { await model.setAlbum(name) } } })) {
            if s.photoAlbum == nil { Text(TX("duration.none")).tag("") }
            ForEach(model.albums, id: \.self) { Text($0).tag($0) }
            if let gone = s.photoAlbum, !model.albums.contains(gone) { Text(gone).tag(gone) }
        }
        .task { await model.loadAlbums() }
        RowState(model: model, row: "photoAlbum")
        }
        LabeledContent(TX("settings.waitingFile")) { // CR-18
            HStack {
                Text(s.waitingFile ?? TX("duration.none")).lineLimit(1).truncationMode(.middle).foregroundStyle(Token.color.textSecondary).help(s.waitingFile ?? "")
                Button(TX("settings.folder.choose")) { Task { await model.chooseWaitingFile() } }
                    .accessibilityLabel("\(TX("settings.waitingFile")): \(TX("settings.folder.choose"))").accessibilityIdentifier("choose.waitingFile")
                if s.waitingFile != nil { Button(TX("settings.waitingFile.remove")) { Task { await model.clearWaitingFile() } } }
            }
        }
        RowState(model: model, row: "waitingFile")
    }
}

struct DayTab: View {
    let model: AppModel

    var body: some View {
        let s = model.settings
        Toggle(TX("settings.calendar"), isOn: Binding(get: { s.calendarInclusion }, set: { model.setInclusion($0) })).toggleStyle(.checkbox)
            .onAppear { model.refreshCalendar() }
        RowState(model: model, row: "calendarInclusion")
        if s.calendarInclusion, !model.calendarsList.isEmpty {
            Section(TX("settings.calendars")) {
                ForEach(model.calendarsList) { c in
                    Toggle(c.title, isOn: Binding(get: { model.isShown(c) }, set: { model.setCalendar(c, $0) })).toggleStyle(.checkbox)
                }
                RowState(model: model, row: "calendars")
            }
        }
        NumberRow(model: model, label: TX("settings.defaultBlock"), setting: .defaultBlock, value: s.defaultBlockMinutes, unit: minutes, step: 5)
        NumberRow(model: model, label: TX("settings.pomodoroFocus"), setting: .pomodoroFocus, value: s.pomodoroFocusMinutes, unit: minutes)
        NumberRow(model: model, label: TX("settings.pomodoroBreak"), setting: .pomodoroBreak, value: s.pomodoroBreakMinutes, unit: minutes)
        NumberRow(model: model, label: TX("settings.threshold"), setting: .threshold, value: s.shortTaskThresholdMinutes, unit: minutes)
        NumberRow(model: model, label: TX("settings.breakLength"), setting: .breakLength, value: s.breakMinutes, unit: minutes)
        Picker(TX("settings.snap"), selection: Binding(get: { s.snapMinutes }, set: { model.set("snapMinutes", $0, label: TX("settings.snap")) })) {
            ForEach([5, 10, 15, 30], id: \.self) { Text(minutes($0)).tag($0) }
        }
        RowState(model: model, row: "snapMinutes")
        NumberRow(model: model, label: TX("settings.minLength"), setting: .minimumItem, value: s.minimumItemMinutes, unit: minutes, step: 5)
    }
}

struct CaptureTab: View {
    let model: AppModel

    var body: some View {
        let s = model.settings
        LabeledContent(TX("settings.hotkey")) { HotkeyRecorder(model: model) }
        if !model.hotkeyActive {
            StateLine(icon: Token.icon.noticeWarning, tint: Token.color.noticeWarning, text: TX("settings.hotkey.notActive", ["hotkey": s.hotkey.label]), id: "hotkey.notActive")
        }
        RowState(model: model, row: "captureHotkey")
        let wanted = s.captureBoard ?? model.boards.first?.id
        let board = wanted.flatMap { id in model.shownBoards.contains { $0.id == id } ? id : nil } ?? ""
        Picker(TX("settings.captureBoard"), selection: Binding(get: { board }, set: { model.set("captureBoard", $0, label: TX("settings.captureBoard")) })) {
            if board.isEmpty { Text(wanted.map(model.title(ofBoard:)) ?? "").tag("") }
            ForEach(model.shownBoards, id: \.id) { Text($0.title).tag($0.id) }
        }
        RowState(model: model, row: "captureBoard")
        Picker(TX("settings.captureQuadrant"), selection: Binding(get: { s.captureQuadrant ?? "" }, set: { model.set("captureQuadrant", $0, label: TX("settings.captureQuadrant")) })) {
            ForEach(s.quadrants, id: \.key) { Text($0.label).tag($0.key) }
            Text(TX("matrix.unsorted")).tag("")
        }
        RowState(model: model, row: "captureQuadrant")
    }
}

/// E25: a click listens for the next key with modifiers; Escape stops listening.
struct HotkeyRecorder: View {
    let model: AppModel
    @State private var monitor: Any?

    var body: some View {
        Button(monitor == nil ? model.settings.hotkey.label : "…") { monitor == nil ? listen() : stop() }
            .accessibilityLabel("\(TX("settings.hotkey")): \(model.settings.hotkey.label)")
            .accessibilityIdentifier("setting.captureHotkey")
            .onDisappear(perform: stop)
    }

    private func listen() {
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let (code, flags, text) = (Int(event.keyCode), event.modifierFlags, event.charactersIgnoringModifiers ?? "")
            MainActor.assumeIsolated {
                if code == 53 { return stop() }
                let names = KeyNames.modifiers(flags)
                guard !names.isEmpty, names != ["shift"] else { return }
                stop()
                Task { await model.setHotkey(Hotkey(keyCode: code, modifiers: names, key: KeyNames.name(code, text))) }
            }
            return nil
        }
    }

    private func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }
}

enum KeyNames {
    static func modifiers(_ flags: NSEvent.ModifierFlags) -> [String] {
        [("control", NSEvent.ModifierFlags.control), ("option", .option), ("shift", .shift), ("command", .command)].filter { flags.contains($0.1) }.map(\.0)
    }

    static func name(_ code: Int, _ text: String) -> String {
        let named = [49: "Space", 36: "Return", 48: "Tab", 51: "Delete", 123: "Left", 124: "Right", 125: "Down", 126: "Up"]
        return named[code] ?? (text.isEmpty ? "Key \(code)" : text.uppercased())
    }
}
