import QuadrantCore
import SwiftUI

/// SF4: a title, where it goes, and nothing else in the way.
struct CapturePage: View {
    let model: AppModel
    @FocusState private var focused: Bool
    @State private var picksDate = false
    @State private var asksMinutes = false
    @State private var minutes = ""
    @State private var minutesRefusal: String?

    var body: some View {
        let c = model.capture
        VStack(alignment: .leading, spacing: Token.space.m) {
            HStack {
                TextField(TX("capture.placeholder"), text: Binding(get: { c.title }, set: { model.typeCapture($0) }))
                    .textFieldStyle(.plain).font(Token.type.title).focused($focused).disabled(c.saving)
                    .onSubmit { model.submitCapture() }
                    .accessibilityLabel(TX("capture.title.aria")).accessibilityIdentifier("capture.title")
                if c.saving { ProgressView().controlSize(.small); SavingMarker() }
                // Escape needs the keyboard; the box can also be closed with the mouse
                Button { model.cancelCapture() } label: { Image(systemName: Token.icon.dismiss).frame(width: Token.size.control, height: Token.size.control).contentShape(Rectangle()) }
                    .buttonStyle(.plain).foregroundStyle(Token.color.textSecondary).disabled(c.saving)
                    .help(TX("common.cancel")).accessibilityLabel(TX("common.cancel")).accessibilityIdentifier("capture.close")
            }
            target(c)
            if let refusal = c.refusal { RefusalLine(text: refusal) }
            if let failure = c.failure {
                HStack { RefusalLine(text: failure); Button(TX("common.retry")) { model.submitCapture() }.disabled(c.retryBlocked || c.saving) }
            }
            Text(TX("capture.hint")).font(Token.type.caption).foregroundStyle(Token.color.textSecondary)
        }
        .padding(Token.space.xl)
        .frame(width: Token.size.captureWidth, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: Token.radius.panel))
        .onAppear { focused = true }
        .onChange(of: c.isOpen) { focused = c.isOpen }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("capture")
    }

    @ViewBuilder private func target(_ c: CaptureState) -> some View {
        switch model.captureTarget {
        case .noStorage: line(TX("capture.noStorage"))
        case .noBoards:
            HStack { line(TX("capture.noBoards")); LinkButton(text: TX("common.chooseBoards")) { model.surfaces?.openSettings(.boards) } }
        case .board(let id, let title, let quadrant, _, let gone):
            HStack(spacing: Token.space.m) {
                Picker(TX("capture.board"), selection: Binding(get: { id }, set: { model.capture.board = $0 })) {
                    ForEach(model.shownBoards.filter { !model.isReadOnly(board: $0.id) }, id: \.id) { Text($0.title).tag($0.id) }
                }
                .fixedSize().accessibilityIdentifier("capture.board")
                Button("\(TX("capture.date")): \(c.due.map(model.formats.day) ?? TX("date.clear"))") { picksDate = true }
                    .accessibilityIdentifier("capture.date")
                    .popover(isPresented: $picksDate) { DateChooser(model: model, due: c.due) { picksDate = false; model.capture.due = $0 } }
                DurationPicker(label: TX("capture.duration"), minutes: c.duration, choose: { model.capture.duration = $0 }, other: { minutesRefusal = nil; asksMinutes = true })
                    .fixedSize().accessibilityIdentifier("capture.duration")
                    .popover(isPresented: $asksMinutes) {
                        MinutesEditor(text: $minutes, refusal: minutesRefusal) {
                            guard let n = Int(minutes), FieldRefusal.duration(n) == nil else { minutesRefusal = TX("refuse.duration.range"); return }
                            asksMinutes = false
                            model.capture.duration = n
                        }
                    }
            }
            .disabled(c.saving)
            Text(TX("capture.target", ["board": title, "quadrant": quadrant])).font(Token.type.callout).foregroundStyle(Token.color.textPrimary).accessibilityIdentifier("capture.target")
            if gone { line(TX("capture.defaultGone", ["board": title])) }
        }
    }

    private func line(_ text: String) -> some View { StateLine(icon: Token.icon.noticeInfo, tint: Token.color.noticeInfo, text: text, id: "capture.line") }
}
