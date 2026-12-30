import AppKit
import QuadrantCore

/// CR-18: the "Waiting on me" card. Its file is read while the popover or the window is open, never at rest.
extension AppModel {
    static let waitingShown = 5
    static let waitingEvery: Double = 60
    static let waitingUndoFor: Double = 8

    private var waitingDoneFile: URL { seams.stateRoot.appendingPathComponent("waiting-done.json") }

    /// What still waits: the list without what was ticked off.
    var waitingItems: [WaitingList.Item] { waiting?.items.filter { !waitingDone.hides($0, at: now) } ?? [] }

    func refreshWaiting() {
        pulse.cancel(.waiting)
        guard let path = settings.waitingFile else {
            waiting = nil
            waitingUnreadable = false
            return
        }
        Task {
            let doneFile = waitingDoneFile
            let list = await readWorker.run { () -> WaitingList? in
                let url = URL(fileURLWithPath: path)
                guard let v = try? url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]), v.isRegularFile == true, (v.fileSize ?? .max) <= WaitingList.maxBytes,
                      let data = try? Data(contentsOf: url) else { return nil }
                return WaitingList.parse(data)
            }
            let done = await stateWorker.run { WaitingDone(try? Data(contentsOf: doneFile)) }
            guard settings.waitingFile == path else { return }
            waitingDone = done
            waiting = list
            waitingUnreadable = list == nil
            guard surfaceVisible else { return }
            pulse.set(.waiting, after: Self.waitingEvery) { [weak self] in
                self?.readClock()
                self?.refreshWaiting()
            }
        }
    }

    /// A web page opens in the browser. A file or folder is only shown in Finder: the list never starts anything.
    func openWaiting(_ item: WaitingList.Item) {
        guard let target = item.target else { return }
        switch target {
        case .web(let url):
            seams.record("opened.jsonl", ["web": url.absoluteString])
            if !seams.isTest { NSWorkspace.shared.open(url) }
        case .file(let url):
            seams.record("opened.jsonl", ["file": url.path])
            if !seams.isTest { NSWorkspace.shared.activateFileViewerSelecting([url]) }
        }
        surfaces?.closePopover()
    }

    /// Hidden at once and kept in the state folder; the source itself is not changed.
    func markWaitingDone(_ item: WaitingList.Item) {
        readClock()
        waitingUndo = item
        pulse.set(.waitingUndo, after: Self.waitingUndoFor) { [weak self] in self?.waitingUndo = nil }
        changeWaitingDone { [now] in $0.add(item.id, at: now) }
    }

    func undoWaitingDone() {
        guard let item = waitingUndo else { return }
        waitingUndo = nil
        pulse.cancel(.waitingUndo)
        changeWaitingDone { $0.remove(item.id) }
    }

    private func changeWaitingDone(_ change: @escaping @Sendable (inout WaitingDone) -> Void) {
        change(&waitingDone)
        let file = waitingDoneFile, zone = zone
        Task {
            // on the state queue the stored file is read again, so two quick clicks both count
            let stored: WaitingDone? = await stateWorker.run {
                var done = WaitingDone(try? Data(contentsOf: file))
                change(&done)
                guard let data = done.data(zone: zone), (try? data.write(to: file, options: .atomic)) != nil else { return nil }
                try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
                return done
            }
            guard stored == nil else { return }
            waitingUndo = nil
            pulse.cancel(.waitingUndo)
            waitingDone = await stateWorker.run { WaitingDone(try? Data(contentsOf: file)) } // not kept: the item shows again
            passing("waitingDone", TX("waiting.notKept"))
        }
    }

    /// The capture box with the title filled in; the user still chooses and saves.
    /// The popover goes first: it would lie over the box and take the keyboard from it.
    func taskFromWaiting(_ item: WaitingList.Item) {
        surfaces?.closePopover()
        openCapture()
        if capture.title.isEmpty { typeCapture(item.title) }
    }

    func chooseWaitingFile() async {
        guard let url = await surfaces?.pickFile() else { return }
        let path = url.path
        guard let data = try? Data(contentsOf: url), WaitingList.parse(data) != nil else {
            return refuseSetting("waitingFile", TX("settings.refuse.waiting", ["file": url.lastPathComponent]))
        }
        await saveSetting("waitingFile", label: TX("settings.waitingFile")) { $0["waitingFile"] = path }
    }

    func clearWaitingFile() async {
        await saveSetting("waitingFile", label: TX("settings.waitingFile")) { $0["waitingFile"] = nil }
    }
}
