import QuadrantCore
import SwiftUI

/// SF1 and SF2: the header, the notices, and one view (P10).
struct MainPage: View {
    let model: AppModel
    let inWindow: Bool

    var body: some View {
        VStack(spacing: Token.space.none) {
            if model.phase == .firstRun {
                FirstRunPage(model: model)
            } else {
                if !inWindow { header.padding(Token.space.l) } else { Color.clear.frame(height: Token.space.m) }
                NoticeStack(model: model)
                content.frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Token.color.background)
        .toolbar { if inWindow, model.phase != .firstRun { toolbar } }
    }

    private var header: some View {
        HStack(spacing: Token.space.m) {
            ViewSwitcher(model: model)
            Spacer(minLength: Token.space.none)
            refresh
            MoreMenu(model: model, inWindow: false)
        }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .principal) { ViewSwitcher(model: model) }
        ToolbarItem(placement: .primaryAction) { refresh }
        ToolbarItem(placement: .primaryAction) { MoreMenu(model: model, inWindow: true) }
    }

    private var refresh: some View {
        Button { model.refresh() } label: { Image(systemName: Token.icon.refresh) }
            .accessibilityLabel(TX("nav.refresh.aria")).help(TX("nav.refresh.aria")).accessibilityIdentifier("nav.refresh")
    }

    @ViewBuilder private var content: some View {
        switch model.phase {
        case .loading, .firstRun: LoadingPage()
        case .noBoards(let folder):
            StoragePage(title: TX("storage.noBoards.title"), text: TX("storage.noBoards.body", ["folder": folder]), choose: nil)
        case .folderGone(let folder): StoragePage(title: nil, text: TX("storage.folderGone", ["folder": folder])) { Task { await model.chooseFolderAgain() } }
        case .iCloudOff(let folder): StoragePage(title: nil, text: TX("storage.iCloudOff", ["folder": folder])) { Task { await model.chooseFolderAgain() } }
        case .ready: pages
        }
    }

    @ViewBuilder private var pages: some View {
        if case .item(let ref)? = model.pushed.last, inWindow, model.view == .matrix, model.pushed.count == 1 {
            GeometryReader { space in
                if space.size.width >= Token.size.windowSplit {
                    HStack(spacing: Token.space.none) {
                        MatrixPage(model: model, inWindow: true)
                        Divider()
                        ItemPage(model: model, ref: ref).frame(width: Token.size.itemPane)
                    }
                } else { ItemPage(model: model, ref: ref) }
            }
        } else {
            switch model.pushed.last {
            case .item(let ref): ItemPage(model: model, ref: ref)
            case .done: DonePage(model: model)
            case nil:
                switch model.view {
                case .home: HomePage(model: model, inWindow: inWindow)
                case .matrix: MatrixPage(model: model, inWindow: inWindow)
                case .day: DayPage(model: model)
                }
            }
        }
    }
}

/// E1: the segmented switcher; a dragged row held over My day for half a second opens it (U12).
struct ViewSwitcher: View {
    let model: AppModel
    @State private var width: CGFloat = 1

    var body: some View {
        Picker(TX("app.name"), selection: Binding(get: { model.view }, set: { model.show($0) })) {
            Text(TX("nav.home")).tag(MainView.home)
            Text(TX("nav.matrix")).tag(MainView.matrix)
            Text(TX("nav.day")).tag(MainView.day)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
        .accessibilityIdentifier("nav.views")
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .onDrop(of: [.text], delegate: SpringDrop(model: model, width: width))
    }
}

struct SpringDrop: DropDelegate {
    let model: AppModel
    let width: CGFloat
    @MainActor private static var wait: Task<Void, Never>?

    private func check(_ info: DropInfo) {
        guard info.location.x > width * 2 / 3, model.view != .day else {
            Self.wait?.cancel()
            Self.wait = nil
            return
        }
        guard Self.wait == nil else { return }
        Self.wait = Task {
            try? await Task.sleep(for: .milliseconds(500))
            if !Task.isCancelled { model.show(.day) }
            Self.wait = nil
        }
    }

    func dropEntered(info: DropInfo) { check(info) }
    func dropUpdated(info: DropInfo) -> DropProposal? { check(info); return DropProposal(operation: .cancel) }
    func dropExited(info: DropInfo) { Self.wait?.cancel(); Self.wait = nil }
    func performDrop(info: DropInfo) -> Bool { false }
}

struct MoreMenu: View {
    let model: AppModel
    let inWindow: Bool

    var body: some View {
        Menu {
            Button(TX("menu.refresh")) { model.refresh() }
            Button(TX("menu.pomodoro")) { model.pomodoro() }
            Button(TX("menu.done")) { model.openDone() }
            Divider()
            if !inWindow { Button(TX("menu.detach")) { model.surfaces?.openWindow() } }
            Button(TX("menu.settings")) { model.surfaces?.openSettings(.general) }
            Button(TX("menu.quit")) { model.surfaces?.quit() }
        } label: { Image(systemName: Token.icon.more) }
            .menuIndicator(.hidden)
            .fixedSize()
            .accessibilityLabel(TX("nav.more.aria"))
            .accessibilityIdentifier("nav.more")
    }
}

struct LoadingPage: View {
    var body: some View {
        VStack(spacing: Token.space.m) {
            ProgressView().controlSize(.small)
            Text(TX("common.loading")).font(Token.type.body).foregroundStyle(Token.color.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("loading")
    }
}

/// V7: no boards, the folder gone, or iCloud Drive off.
struct StoragePage: View {
    let title: String?
    let text: String
    var choose: (() -> Void)?

    var body: some View {
        VStack(spacing: Token.space.l) {
            if let title { Text(title).font(Token.type.title).accessibilityAddTraits(.isHeader) }
            Text(text).font(Token.type.body).foregroundStyle(Token.color.textSecondary).multilineTextAlignment(.center)
            if let choose { Button(TX("storage.chooseAgain"), action: choose) }
        }
        .padding(Token.space.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain).accessibilityIdentifier("storage")
    }
}

/// V5: the tasks completed within the restore window.
struct DonePage: View {
    let model: AppModel

    var body: some View {
        let hours = model.settings.restoreWindowHours
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Token.space.m) {
                BackButton(model: model)
                Text(TX(hours == 1 ? "done.title.one" : "done.title.other", ["hours": String(hours)])).font(Token.type.title).accessibilityAddTraits(.isHeader)
                let tasks = model.doneTasks.filter { $0.completedAt.map { DoneList.withinWindow($0, now: model.now, windowHours: hours) } ?? false }
                if tasks.isEmpty { Text(TX("done.empty", ["hours": String(hours)])).font(Token.type.body).foregroundStyle(Token.color.textSecondary) }
                ForEach(tasks, id: \.rowKey) { row($0) }
            }
            .padding(Token.space.xl)
        }
        .accessibilityElement(children: .contain).accessibilityIdentifier("done")
    }

    private func row(_ task: TaskItem) -> some View {
        HStack(spacing: Token.space.m) {
            Image(systemName: Token.icon.done).foregroundStyle(Token.color.textSecondary).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Token.space.xs) {
                Text(task.title).font(Token.type.body).lineLimit(2)
                Text(TX("row.board", ["board": model.title(ofBoard: task.boardId)])).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
            }
            Spacer(minLength: Token.space.none)
            if model.isSaving(task) { SavingMarker(title: task.title) }
            if let at = task.completedAt { Text(TX("done.completedAt", ["when": model.formats.when(at.date)])).font(Token.type.caption).foregroundStyle(Token.color.textSecondary) }
            Button { model.restore(task) } label: { Label(TX("done.restore"), systemImage: Token.icon.restore) }
                .writeControl(TX("done.restore.aria", ["title": task.title]), model.isSaving(task) ? TX("common.saving") : model.readOnlyReason(task.boardId))
                .accessibilityIdentifier("done.restore")
        }
        .padding(Token.space.m)
        .background(Token.color.surface, in: RoundedRectangle(cornerRadius: Token.radius.row))
        .accessibilityElement(children: .contain)
    }
}

/// V6: one step at a time, one sentence, the safe choice on the right.
struct FirstRunPage: View {
    let model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.xl) {
            step
            if let text = model.firstRun.failure ?? model.firstRun.untrusted { RefusalLine(text: text) }
            Spacer(minLength: Token.space.none)
            HStack {
                Button(TX("menu.quit")) { model.surfaces?.quit() }
                if !model.firstRun.past.isEmpty { Button(TX("first.back")) { model.firstBack() } }
                Spacer()
                if model.firstRun.busy { ProgressView().controlSize(.small) }
            }
        }
        .padding(Token.space.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .contain).accessibilityIdentifier("firstRun")
    }

    @ViewBuilder private var step: some View {
        switch model.firstRun.step {
        case .welcome:
            Text(TX("first.welcome.title")).font(Token.type.largeTitle).accessibilityAddTraits(.isHeader)
            line(TX("first.welcome.body"))
            choices { iCloud; choose("first.chooseFolder").keyboardShortcut(.defaultAction) }
        case .kbFound(let folder, let count):
            line(TX(count == 1 ? "first.kbFound.one" : "first.kbFound.other", ["folder": folder, "count": String(count)]))
            choices { iCloud; Button(TX("first.confirmKB")) { Task { await model.firstConfirmKB(folder: folder) } }.keyboardShortcut(.defaultAction) }
        case .notKB(let folder):
            line(TX("first.notKB", ["folder": folder]))
            choices { iCloud; choose("first.chooseAgain").keyboardShortcut(.defaultAction) }
        case .kbCommand(let folder):
            line(TX("first.kbCommand"))
            choices { iCloud; Button(TX("first.chooseFile")) { Task { await model.firstChooseCommand(folder: folder) } }.keyboardShortcut(.defaultAction) }
        case .calendar:
            line(TX("first.calendar.intro"))
            choices {
                Button(TX("common.notNow")) { model.firstStep(.photo) }
                Button(TX("common.continue")) { Task { await model.firstCalendars() } }.keyboardShortcut(.defaultAction)
            }
        case .calendars:
            line(TX("first.calendar.choose"))
            ForEach(model.calendarsList) { c in
                Toggle(c.title, isOn: Binding(get: { model.firstRun.picked.contains(c.id) }, set: { on in
                    if on { model.firstRun.picked.insert(c.id) } else { model.firstRun.picked.remove(c.id) }
                })).toggleStyle(.checkbox)
            }
            choices { Button(TX("common.continue")) { Task { await model.firstCalendarsChosen() } }.keyboardShortcut(.defaultAction) }
        case .photo:
            line(TX("first.photo.intro"))
            choices {
                Button(TX("common.notNow")) { model.firstStep(.start) }
                Button(TX("common.continue")) { Task { await model.firstPhotos() } }.keyboardShortcut(.defaultAction)
            }
        case .albums:
            Picker(TX("first.photo.choose"), selection: Binding(get: { model.firstRun.album ?? "" }, set: { model.firstRun.album = $0.isEmpty ? nil : $0 })) {
                Text(TX("duration.none")).tag("")
                ForEach(model.albums, id: \.self) { Text($0).tag($0) }
            }
            choices { start }
        case .start:
            Text(TX("first.welcome.title")).font(Token.type.largeTitle).accessibilityAddTraits(.isHeader)
            choices { start }
        }
    }

    private func line(_ text: String) -> some View { Text(text).font(Token.type.body).fixedSize(horizontal: false, vertical: true) }
    private var iCloud: some View { Button(TX("first.useICloud")) { Task { await model.firstUseICloud() } } }
    private var start: some View { Button(TX("first.start")) { Task { await model.finishFirstRun() } }.keyboardShortcut(.defaultAction) }
    private func choose(_ key: String) -> some View { Button(TX(key)) { Task { await model.firstChooseFolder() } } }
    private func choices(@ViewBuilder _ buttons: () -> some View) -> some View { HStack(spacing: Token.space.m) { Spacer(); buttons() }.disabled(model.firstRun.busy) }
}
