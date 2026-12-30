import Foundation
import QuadrantCore

/// Names one typed field of the item view. The typed text lives in the model (P8).
struct DraftKey: Hashable, Sendable {
    enum Field: Hashable, Sendable {
        case title, description, newSubtask, newLink, newNote, subtask(Int), link(Int), note(Int)
    }
    var ref: TaskRef
    var field: Field
}

struct Draft: Equatable {
    var text: String
    /// The hash of the task when the typing began: another one later is an outside change (US-09 AC15).
    var baseHash: String
    /// The stored text the typing began on: finds the entry of a list again after an outside change.
    var original = ""
}

/// An open task that another program completed, moved or removed (V3 E19).
struct GoneItem: Equatable {
    var task: TaskItem
    var done: Bool
    var writer: String
}

extension AppModel {
    func storedText(_ field: DraftKey.Field, _ t: TaskItem) -> String {
        switch field {
        case .title: return t.title
        case .description: return t.description.joined(separator: "\n")
        case .newSubtask, .newLink, .newNote: return ""
        case .subtask(let i): return t.subtasks.indices.contains(i) ? t.subtasks[i].text : ""
        case .link(let i): return t.links.indices.contains(i) ? t.links[i] : ""
        case .note(let i): return t.notes.indices.contains(i) ? t.notes[i] : ""
        }
    }

    func text(_ key: DraftKey, _ task: TaskItem) -> String { drafts[key]?.text ?? storedText(key.field, task) }

    func type(_ text: String, into key: DraftKey, _ task: TaskItem) {
        guard text != self.text(key, task) else { return }
        focusedDraft = key
        refusals[key] = nil
        if text == storedText(key.field, task) { drafts[key] = nil; return }
        drafts[key] = Draft(text: text, baseHash: drafts[key]?.baseHash ?? storedHash(task),
                            original: drafts[key]?.original ?? storedText(key.field, task))
    }

    /// Escape puts back the stored value; true when there was something to put back.
    @discardableResult
    func revert(_ key: DraftKey?) -> Bool {
        guard let key, drafts[key] != nil || refusals[key] != nil else { return false }
        drafts[key] = nil
        refusals[key] = nil
        return true
    }

    func dropDrafts(of ref: TaskRef) {
        drafts = drafts.filter { $0.key.ref != ref }
        refusals = refusals.filter { $0.key.ref != ref }
        conflicts[ref] = nil
    }

    /// Typed text of the entries below a removed one follows its entry.
    func shiftDrafts(_ ref: TaskRef, removed: DraftKey.Field) {
        func shifted(_ field: DraftKey.Field) -> DraftKey.Field? {
            switch (field, removed) {
            case (.subtask(let i), .subtask(let r)): return i == r ? nil : .subtask(i > r ? i - 1 : i)
            case (.link(let i), .link(let r)): return i == r ? nil : .link(i > r ? i - 1 : i)
            case (.note(let i), .note(let r)): return i == r ? nil : .note(i > r ? i - 1 : i)
            default: return field
            }
        }
        var moved: [DraftKey: Draft] = [:]
        for (key, draft) in drafts {
            if key.ref != ref { moved[key] = draft } else if let field = shifted(key.field) { moved[DraftKey(ref: ref, field: field)] = draft }
        }
        drafts = moved
    }

    func fieldName(_ field: DraftKey.Field) -> String {
        switch field {
        case .title: return TX("item.title")
        case .description: return TX("item.description")
        case .newSubtask, .subtask: return TX("item.subtasks")
        case .newLink, .link: return TX("item.links")
        case .newNote, .note: return TX("item.notes")
        }
    }

    func refusal(_ field: DraftKey.Field, _ text: String, _ t: TaskItem) -> FieldRefusal? {
        let name = fieldName(field)
        switch field {
        case .title: return FieldRefusal.title(text, fieldName: name)
        case .description: return FieldRefusal.description(text, fieldName: name)
        case .newSubtask: return FieldRefusal.subtask(text, count: t.subtasks.count + 1, fieldName: name)
        case .subtask: return FieldRefusal.subtask(text, count: t.subtasks.count, fieldName: name)
        case .newLink: return FieldRefusal.link(text, count: t.links.count + 1)
        case .link: return FieldRefusal.link(text, count: t.links.count)
        case .newNote: return FieldRefusal.note(text, count: t.notes.count + 1, fieldName: name)
        case .note: return FieldRefusal.note(text, count: t.notes.count, fieldName: name)
        }
    }

    func refuse(_ key: DraftKey, _ refusal: FieldRefusal) {
        let text = TX(refusal.key, refusal.values)
        refusals[key] = text
        announce(text)
    }

    /// Return, or Command-Return in the description: checks the typed text and saves it.
    func commit(_ key: DraftKey) {
        guard !pending.contains(where: { $0.draft == key }) else { return } // a second Return while it saves
        guard let draft = drafts[key], let task = task(key.ref), conflicts[key.ref] == nil, !isReadOnly(board: task.boardId) else { return }
        let typed = draft.text.replacingOccurrences(of: "\r\n", with: "\n")
        let blank = typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if blank, key.field != .title, key.field != .description { return revertBlank(key) }
        if let refusal = refusal(key.field, typed, task) { return refuse(key, refusal) }
        refusals[key] = nil
        save(typed, key, task)
    }

    /// An empty line is never stored: an empty add field stays as it is, an emptied entry goes back.
    private func revertBlank(_ key: DraftKey) { revert(key) }

    private func save(_ text: String, _ key: DraftKey, _ t: TaskItem) {
        switch key.field {
        case .title: setTitle(t, text.trimmingCharacters(in: .whitespaces), draft: key)
        case .description: setDescription(t, text, draft: key)
        case .newSubtask: setSubtasks(t, t.subtasks + [Subtask(text: text, done: false)], draft: key)
        case .subtask(let i):
            guard t.subtasks.indices.contains(i) else { return }
            var list = t.subtasks
            list[i].text = text
            setSubtasks(t, list, draft: key)
        case .newLink: setLinks(t, t.links + [text], draft: key)
        case .link(let i): setLinks(t, replacing(t.links, i, text), draft: key)
        case .newNote: setNotes(t, t.notes + [text], draft: key)
        case .note(let i): setNotes(t, replacing(t.notes, i, text), draft: key)
        }
    }

    private func replacing(_ list: [String], _ i: Int, _ text: String) -> [String] {
        var list = list
        if list.indices.contains(i) { list[i] = text }
        return list
    }

    // MARK: outside changes while an item is open

    func settleDrafts() {
        for (ref, group) in Dictionary(grouping: drafts, by: \.key.ref) {
            guard let task = storedTask(ref), conflicts[ref] == nil, !isSaving(task),
                  let base = group.first?.value.baseHash, ledger.current(base) != task.hash,
                  !failures.contains(where: { $0.taskId == ref.id }) else { continue }
            conflicts[ref] = TX("notice.writer.unknown")
            Task {
                if let name = await writer(of: task), conflicts[ref] != nil { conflicts[ref] = name }
                announce(TX("item.conflict", ["title": task.title, "writer": conflicts[ref] ?? ""]))
            }
        }
    }

    /// Keep my version: the typed text is saved on top of the stored task (US-09 AC17).
    func keepMine(_ ref: TaskRef) {
        guard let task = storedTask(ref) else { return }
        conflicts[ref] = nil
        clearNotice(key: "outside:\(ref.id ?? "")")
        for old in drafts.keys where old.ref == ref {
            guard var draft = drafts[old] else { continue }
            drafts[old] = nil
            let key = DraftKey(ref: ref, field: place(old.field, of: draft.original, in: task))
            draft.baseHash = task.hash
            drafts[key] = draft
            commit(key)
        }
    }

    /// Where an entry of a list is now: at its old text, else it is added again (US-09 AC17).
    private func place(_ field: DraftKey.Field, of text: String, in t: TaskItem) -> DraftKey.Field {
        switch field {
        case .subtask: return t.subtasks.firstIndex { $0.text == text }.map { .subtask($0) } ?? .newSubtask
        case .link: return t.links.firstIndex(of: text).map { .link($0) } ?? .newLink
        case .note: return t.notes.firstIndex(of: text).map { .note($0) } ?? .newNote
        default: return field
        }
    }

    func useTheirs(_ ref: TaskRef) {
        clearNotice(key: "outside:\(ref.id ?? "")")
        dropDrafts(of: ref)
    }

    /// Follows open items: an id that was just written, or a task that is done or gone outside.
    func settleOpenItems() {
        for (n, page) in pushed.enumerated() {
            guard case .item(let ref) = page else { continue }
            if let task = storedTask(ref), task.state != .done {
                extras.lastSeen[ref] = task
                goneItems[ref] = nil
            } else if let last = extras.lastSeen[ref], !pending.contains(where: { $0.ref == ref }) {
                if ref.id == nil, let same = contents[last.boardId]?.tasks.first(where: { $0.title == last.title && $0.id != nil }) {
                    renameDrafts(ref, TaskRef(same))
                    extras.lastSeen[TaskRef(same)] = same
                    pushed[n] = .item(TaskRef(same))
                } else if goneItems[ref] == nil {
                    noteGone(ref, last)
                }
            }
        }
    }

    private func renameDrafts(_ old: TaskRef, _ new: TaskRef) {
        for (key, value) in drafts where key.ref == old {
            drafts[key] = nil
            drafts[DraftKey(ref: new, field: key.field)] = value
        }
    }

    private func noteGone(_ ref: TaskRef, _ last: TaskItem) {
        guard boards.contains(where: { $0.id == last.boardId && contents[$0.id]?.health != .unreadable }) else { return }
        goneItems[ref] = GoneItem(task: last, done: storedTask(ref)?.state == .done, writer: TX("notice.writer.unknown"))
        guard let id = ref.id else { return }
        let all = boards, seen = last.hash
        Task {
            let done = await readWorker.run { [cache] in !cache.completed([id], boards: all).isEmpty }
            guard goneItems[ref] != nil else { return }
            goneItems[ref]?.done = done
            let name = await writer(id) { $0 != seen }
            guard goneItems[ref] != nil else { return }
            if let name { goneItems[ref]?.writer = name }
            if let gone = goneItems[ref] { announce(goneText(gone)) }
        }
    }

    func goneText(_ gone: GoneItem) -> String {
        TX(gone.done ? "item.doneOutside" : "item.goneOutside", ["title": gone.task.title, "writer": gone.writer])
    }
}
