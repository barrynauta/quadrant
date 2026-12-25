import AppKit
import QuadrantCore

/// CR-18: the "Waiting on me" card. Its file is read while the popover or the window is open, never at rest.
extension AppModel {
    static let waitingShown = 5
    static let waitingEvery: Double = 60

    func refreshWaiting() {
        pulse.cancel(.waiting)
        guard let path = settings.waitingFile else {
            waiting = nil
            waitingUnreadable = false
            return
        }
        Task {
            let list = await readWorker.run { () -> WaitingList? in
                let url = URL(fileURLWithPath: path)
                guard let v = try? url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]), v.isRegularFile == true, (v.fileSize ?? .max) <= WaitingList.maxBytes,
                      let data = try? Data(contentsOf: url) else { return nil }
                return WaitingList.parse(data)
            }
            guard settings.waitingFile == path else { return }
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
