import QuadrantCore
import SwiftUI

/// V2 Matrix: one board in its quadrants as a grid: two columns in the popover (CR-03), the set number in the window (P10).
struct MatrixPage: View {
    let model: AppModel
    let inWindow: Bool

    /// CR-05 (Barry, 23 Dec 2026): "All boards" in the board menu, as in Focus Board.
    static let allId = "*all*"
    private var showsAll: Bool { (model.boardId == Self.allId || model.boardId == nil) && !model.shownBoards.isEmpty } // All is the default, as in Focus Board
    private var allTasks: [TaskItem] { model.shownBoards.flatMap { model.tasks(of: $0.id) } }

    var body: some View {
        if let board = showsAll ? Board(id: Self.allId, title: TX("matrix.allBoards", ["count": String(allTasks.count)]), file: URL(fileURLWithPath: "/"), doneFile: URL(fileURLWithPath: "/"), order: 0) : model.matrixBoard {
            let health = showsAll ? .ok : (model.contents[board.id]?.health ?? .ok)
            VStack(alignment: .leading, spacing: Token.space.m) {
                header(board)
                if !showsAll { BoardStateLine(model: model, board: board, health: health) }
                if ![.downloading, .notAvailableOffline, .unreadable].contains(health) { sections(board) }
            }
            .padding(.top, Token.space.m)
            .frame(maxHeight: .infinity, alignment: .top)
            .accessibilityElement(children: .contain).accessibilityIdentifier("matrix")
        } else {
            NoBoardsShown(model: model).frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private func header(_ board: Board) -> some View {
        HStack(spacing: Token.space.m) {
            Menu {
                Button { model.boardId = Self.allId; model.viewChanged() } label: {
                    let t = TX("matrix.allBoards", ["count": String(allTasks.count)])
                    if showsAll { Label(t, systemImage: Token.icon.check) } else { Text(t) }
                }
                Divider()
                ForEach(model.shownBoards, id: \.id) { b in
                    Button { model.boardId = b.id; model.viewChanged() } label: { if b.id == board.id { Label(b.title, systemImage: Token.icon.check) } else { Text(b.title) } }
                }
            } label: { Text(TX("matrix.board", ["board": board.title])) }
                .fixedSize()
                .accessibilityLabel(TX("matrix.board.aria", ["board": board.title]))
                .accessibilityIdentifier("matrix.board")
            chip
            Spacer(minLength: Token.space.none)
        }
        .padding(.horizontal, Token.space.xl)
    }

    private var chip: some View {
        let saved = model.settings.horizon
        let switched = model.showAllDates && saved.days != nil
        let text = switched ? TX("horizon.chip.switched") : saved.days == nil ? TX("horizon.chip.all") : TX("horizon.chip.saved", ["horizon": HorizonChoice.name(saved)])
        return HStack(spacing: Token.space.xs) {
            Image(systemName: switched ? Token.icon.shown : Token.icon.onDay).accessibilityHidden(true)
            Text(text).accessibilityIdentifier("horizon.chip")
        }
        .font(Token.type.caption)
        .foregroundStyle(Token.color.textSecondary)
        .padding(.horizontal, Token.space.s).padding(.vertical, Token.space.xs)
        .background(Token.color.surfaceSunken, in: RoundedRectangle(cornerRadius: Token.radius.chip))
    }

    @ViewBuilder private func sections(_ board: Board) -> some View {
        let m = MatrixView.build(tasks: showsAll ? allTasks : model.tasks(of: board.id), quadrants: model.settings.quadrants, horizon: model.horizon, today: model.today)
        let empty = m.quadrants.allSatisfy { $0.tasks.isEmpty } && m.unsorted.isEmpty && m.hiddenCount == 0
        // CR-06 (Barry, 23 Dec 2026, "each quadrant has a fixed size"): the grid fills the page and every cell scrolls on its own
        VStack(alignment: .leading, spacing: Token.space.l) {
            if empty { Text(TX("matrix.emptyBoard")).font(Token.type.body).foregroundStyle(Token.color.textSecondary) }
            // CR-03 (Barry, 22 Dec 2026): the matrix is a grid everywhere; the popover always shows two columns (2x2)
            grid(m, board, columns: inWindow ? model.settings.matrixColumns : 2)
            if !m.unsorted.isEmpty || !empty {
                QuadrantSection(model: model, board: board, quadrant: nil, tasks: m.unsorted, collapsible: !inWindow, fixed: true)
                    .frame(maxHeight: m.unsorted.isEmpty ? 90 : 150)
            }
            HiddenCountLine(model: model, hidden: m.hiddenCount)
        }
        .padding(.horizontal, Token.space.xl)
        .padding(.bottom, Token.space.xl)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func grid(_ m: MatrixView, _ board: Board, columns: Int) -> some View {
        let rows = stride(from: 0, to: m.quadrants.count, by: columns).map { Array(m.quadrants[$0..<min($0 + columns, m.quadrants.count)]) }
        return ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
            HStack(alignment: .top, spacing: Token.space.l) {
                ForEach(row, id: \.quadrant.key) { QuadrantSection(model: model, board: board, quadrant: $0.quadrant, tasks: $0.tasks, collapsible: false, fixed: true) }
                ForEach(row.count..<max(columns, row.count), id: \.self) { _ in Color.clear.frame(maxWidth: .infinity, maxHeight: Token.size.hairline) }
            }
            .frame(maxHeight: .infinity)
        }
    }
}

/// One quadrant, or the unsorted strip; a row can be dropped on it (P4).
struct QuadrantSection: View {
    let model: AppModel
    let board: Board
    let quadrant: Quadrant?
    let tasks: [TaskItem]
    let collapsible: Bool
    var fixed = false
    @State private var targeted = false

    private var key: String { quadrant?.key ?? "unsorted" }
    private var folded: Bool { collapsible && model.collapsed.contains(key) }

    var minHeight: CGFloat = 0
    private var tint: Color { Token.quadrant.tint(quadrant?.key, in: model.settings.quadrants) ?? Token.quadrant.unsorted }
    private var ink: Color { Token.quadrant.ink(quadrant?.key) }

    var body: some View {
        VStack(alignment: .leading, spacing: Token.space.none) {
            header
                .padding(.horizontal, Token.space.l).padding(.vertical, Token.space.m)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(tint.opacity(0.28))
            if !folded {
                if fixed {
                    ScrollView { content.padding(Token.space.m) }.scrollIndicators(.automatic)
                } else { content.padding(Token.space.m) }
            }
        }
        .frame(maxWidth: .infinity, minHeight: folded ? 0 : minHeight, maxHeight: fixed && !folded ? .infinity : nil, alignment: .topLeading)
        .background(quadrant == nil ? Token.color.surfaceSunken : Token.color.surface)
        .clipShape(RoundedRectangle(cornerRadius: Token.radius.card))
        .overlay(RoundedRectangle(cornerRadius: Token.radius.card).strokeBorder(targeted ? Token.color.accent : tint.opacity(0.4), lineWidth: targeted ? 2 : 1))
        .dropDestination(for: String.self) { items, _ in
            guard let task = DragText.task(items.first, in: model) else { return false }
            model.moveTo(quadrant: quadrant?.key, task)
            return true
        } isTargeted: { targeted = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(quadrant?.label ?? TX("matrix.unsorted"))
        .accessibilityIdentifier("quadrant.\(key)")
    }

    @ViewBuilder private var content: some View {
        if tasks.isEmpty {
            Text(TX("matrix.quadrant.empty")).font(Token.type.callout).foregroundStyle(Token.color.textTertiary)
                .frame(maxWidth: .infinity).padding(Token.space.l)
        } else { TaskList(model: model, tasks: tasks, whole: true) }
    }

    @ViewBuilder private var header: some View {
        let text = HStack(spacing: Token.space.m) {
            Text(quadrant?.label ?? TX("matrix.unsorted")).font(Token.type.headline).foregroundStyle(Token.color.textPrimary)
            if let sub = quadrant.flatMap({ Token.quadrant.subtitle[$0.key] }) { Text(sub).font(Token.type.callout.weight(.medium)).foregroundStyle(Token.color.textSecondary) }
            Spacer(minLength: Token.space.none)
            Text(String(tasks.count)).font(Token.type.callout.monospacedDigit().weight(.semibold)).foregroundStyle(Token.color.textSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TX("matrix.quadrant.count", ["label": quadrant?.label ?? TX("matrix.unsorted"), "count": String(tasks.count)]))
        if collapsible {
            Button {
                if folded { model.collapsed.remove(key) } else { model.collapsed.insert(key) }
            } label: {
                HStack(spacing: Token.space.s) {
                    Image(systemName: folded ? Token.icon.forward : Token.icon.unfolded).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
                    text
                    Spacer(minLength: Token.space.none)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
        } else {
            text.accessibilityAddTraits(.isHeader)
        }
    }
}

/// E5: what is wrong with the board, under its name.
struct BoardStateLine: View {
    let model: AppModel
    let board: Board
    let health: BoardHealth

    var body: some View {
        let count = model.contents[board.id]?.tasks.count ?? 0
        VStack(alignment: .leading, spacing: Token.space.s) {
            // a board over its limit can also have lines that cannot be read
            if health == .overCapacity, !(model.contents[board.id]?.parsed?.unreadableLines.isEmpty ?? true) { line("board.unreadableLine", Token.icon.noticeWarning, Token.color.noticeWarning) }
            switch health {
            case .ok: EmptyView()
            case .warningUnreadableLines: line("board.unreadableLine", Token.icon.noticeWarning, Token.color.noticeWarning)
            case .unreadable: line("board.unreadable", Token.icon.noticeError, Token.color.noticeError)
            case .downloading: HStack { line("board.downloading", Token.icon.downloading, Token.color.noticeInfo); ProgressView().controlSize(.small) }
            case .notAvailableOffline:
                HStack {
                    line("board.offline", Token.icon.offline, Token.color.noticeWarning)
                    Button(TX("common.retry")) { model.retryDownload(board) }
                }
            case .overCapacity: line("board.capacity", Token.icon.noticeWarning, Token.color.noticeWarning, count)
            }
        }
        .padding(.horizontal, Token.space.xl)
    }

    private func line(_ key: String, _ icon: String, _ tint: Color, _ count: Int = 0) -> some View {
        StateLine(icon: icon, tint: tint, text: TX(key, ["board": board.title, "count": count.formatted(.number)]), id: "board.state")
    }
}
