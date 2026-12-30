import QuadrantCore
import SwiftUI

/// CR-18: what waits on the user, on Home above the tasks. No card when nothing waits and every source was checked.
struct WaitingCard: View {
    let model: AppModel
    @State private var all = false

    var body: some View {
        let items = model.waitingItems
        let stale = model.waiting?.stale(at: model.now) ?? []
        if !items.isEmpty || !stale.isEmpty || model.waitingUnreadable || model.waitingUndo != nil {
            VStack(alignment: .leading, spacing: Token.space.s) {
                Label(TX("waiting.title", ["count": String(items.count)]), systemImage: Token.icon.waiting).font(Token.type.headline)
                    .accessibilityAddTraits(.isHeader).accessibilityIdentifier("waiting.title")
                ForEach(all ? items : Array(items.prefix(AppModel.waitingShown))) { WaitingRow(model: model, item: $0) }
                if items.count > AppModel.waitingShown {
                    LinkButton(text: all ? TX("waiting.less") : TX("waiting.more", ["count": String(items.count - AppModel.waitingShown)])) { all.toggle() }
                }
                if let undone = model.waitingUndo {
                    HStack(spacing: Token.space.m) {
                        Text(TX("waiting.doneLine", ["title": undone.title])).font(Token.type.callout).foregroundStyle(Token.color.textSecondary).lineLimit(1).truncationMode(.middle)
                        Button(TX("waiting.undo")) { model.undoWaitingDone() }.buttonStyle(.link).accessibilityIdentifier("waiting.undo")
                    }
                }
                ForEach(stale, id: \.name) { s in
                    StateLine(icon: Token.icon.noticeWarning, tint: Token.color.noticeWarning,
                              text: s.checkedAt.map { TX("waiting.stale", ["source": s.name, "time": model.formats.when($0)]) } ?? TX("waiting.never", ["source": s.name]), id: "waiting.stale")
                }
                if model.waitingUnreadable {
                    StateLine(icon: Token.icon.noticeWarning, tint: Token.color.noticeWarning, text: TX("waiting.unreadable"), id: "waiting.unreadable")
                }
            }
            .padding(Token.space.l)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Token.color.surfaceSunken, in: RoundedRectangle(cornerRadius: Token.radius.card))
            .accessibilityElement(children: .contain).accessibilityIdentifier("waiting")
        }
    }
}

struct WaitingRow: View {
    let model: AppModel
    let item: WaitingList.Item

    private var details: String {
        item.since.map { TX("waiting.since", ["source": item.source, "time": model.formats.when($0)]) } ?? item.source
    }

    var body: some View {
        HStack(spacing: Token.space.m) {
            Button { model.openWaiting(item) } label: {
                VStack(alignment: .leading, spacing: Token.space.xs) {
                    Text(verbatim: item.title).font(Token.type.body).foregroundStyle(Token.color.textPrimary).lineLimit(2).multilineTextAlignment(.leading)
                    Text(verbatim: details).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(item.target == nil)
            .accessibilityLabel("\(item.title), \(details)").accessibilityIdentifier("waiting.open")
            action("waiting.makeTask", Token.icon.addQuick) { model.taskFromWaiting(item) }
            action("waiting.done", Token.icon.check) { model.markWaitingDone(item) }
        }
    }

    private func action(_ key: String, _ icon: String, _ run: @escaping () -> Void) -> some View {
        Button(action: run) { Label(TX(key), systemImage: icon).labelStyle(.titleAndIcon) }
            .buttonStyle(.bordered).controlSize(.small).fixedSize()
            .help(TX("\(key).help")).accessibilityLabel(TX("\(key).aria", ["title": item.title])).accessibilityIdentifier(key)
    }
}
