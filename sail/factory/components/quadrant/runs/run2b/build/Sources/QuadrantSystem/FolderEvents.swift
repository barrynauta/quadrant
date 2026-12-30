import CoreServices
import Foundation
import QuadrantCore

/// FSEvents on a set of folders, 0.3 s latency (AD-10).
public final class FolderEvents: FileEvents {
    private var stream: FSEventStreamRef?
    private var box: Unmanaged<Box>?
    private let queue = DispatchQueue(label: "quadrant.fileevents", qos: .utility)

    final class Box: Sendable {
        let onChange: @Sendable () -> Void
        init(_ onChange: @escaping @Sendable () -> Void) { self.onChange = onChange }
    }

    public init() {}

    public func start(_ folders: [URL], onChange: @escaping @Sendable () -> Void) -> Bool {
        stop()
        let paths = folders.map(\.path).filter { FileManager.default.fileExists(atPath: $0) }
        guard !paths.isEmpty else { return false }
        let box = Unmanaged.passRetained(Box(onChange))
        self.box = box
        var context = FSEventStreamContext(version: 0, info: box.toOpaque(), retain: nil, release: nil, copyDescription: nil)
        let callback: FSEventStreamCallback = { _, info, _, _, _, _ in
            guard let info else { return }
            Unmanaged<Box>.fromOpaque(info).takeUnretainedValue().onChange()
        }
        let flags = FSEventStreamCreateFlags(kFSEventStreamCreateFlagFileEvents | kFSEventStreamCreateFlagNoDefer | kFSEventStreamCreateFlagWatchRoot)
        guard let made = FSEventStreamCreate(nil, callback, &context, paths as CFArray, FSEventStreamEventId(kFSEventStreamEventIdSinceNow), 0.3, flags) else {
            stop()
            return false
        }
        stream = made
        FSEventStreamSetDispatchQueue(made, queue)
        guard FSEventStreamStart(made) else {
            stop()
            return false
        }
        return true
    }

    public func stop() {
        if let stream {
            FSEventStreamStop(stream)
            FSEventStreamInvalidate(stream)
            FSEventStreamRelease(stream)
        }
        stream = nil
        // the queue is serial: after this block no callback can still use the box
        if let box { queue.async { box.release() } }
        box = nil
    }

    deinit { stop() }
}
