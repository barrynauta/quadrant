import Foundation
import QuadrantCore
import QuadrantSystem

/// One wording from texts.json with its `{placeholders}` filled.
func TX(_ key: String, _ values: [String: String] = [:]) -> String {
    var text = AppTextTable.all[key] ?? key
    for (k, v) in values { text = text.replacingOccurrences(of: "{\(k)}", with: v) }
    return text
}

/// Everything outside the process, chosen once at launch from the environment (docs/TEST-SEAMS.md).
/// With `QUADRANT_STATE_DIR` set the app runs apart from the user's own Mac: no network, no Photos,
/// no Calendar, no Warp, no login item and no notification centre unless a fixture plays them.
public struct Seams: Sendable {
    public let environment: [String: String]
    public let clock: any TimeSource
    public let stateRoot: URL
    public let isTest: Bool

    public init(environment: [String: String] = ProcessInfo.processInfo.environment) {
        self.environment = environment
        let test = !(environment["QUADRANT_STATE_DIR"] ?? "").isEmpty
        isTest = test
        let seeded = ["QUADRANT_NOW", "QUADRANT_NOW_FILE", "QUADRANT_CLOCK_FILE", "TZ"].contains { environment[$0] != nil }
        clock = seeded ? ClockFactory.app(environment: environment) : SystemClock()
        stateRoot = StateStore.defaultRoot(environment: environment)
    }

    func value(_ name: String) -> String? { environment[name].flatMap { $0.isEmpty ? nil : $0 } }

    var standinFolder: URL? { value("STANDIN_DIR").map { URL(fileURLWithPath: $0, isDirectory: true) } }
    var cacheFolder: URL { stateRoot.appendingPathComponent("cache", isDirectory: true) }
    var stintStatus: URL { StintCLI.statusFile(environment: environment) }
    var clockFile: String? { value("QUADRANT_NOW_FILE") }

    /// The environment of a child process: the same seams, and a running test clock handed on at its present time.
    func childEnvironment() -> [String: String] {
        var e = environment
        if clockFile == nil, value("QUADRANT_NOW") != nil || clock is JumpClock { e["QUADRANT_NOW"] = TimeMath.iso(clock.now, in: clock.zone) }
        if clock is JumpClock {
            e["TZ"] = clock.zone.identifier
            e["QUADRANT_CLOCK_FILE"] = nil // the child starts at the present time of the app
        }
        return e
    }

    /// The time of the injected clock, for the record files.
    var stamp: String { TimeMath.iso(clock.now, in: clock.zone) }

    /// The bundled `focus` next to the app's own program, or the override of the tests.
    var focusCommand: String {
        if let path = value("QUADRANT_FOCUS_COMMAND") { return path }
        let bundled = Bundle.main.bundleURL.appendingPathComponent("Contents/Helpers/focus")
        if FileManager.default.isExecutableFile(atPath: bundled.path) { return bundled.path }
        return (Bundle.main.executableURL ?? URL(fileURLWithPath: CommandLine.arguments[0])).deletingLastPathComponent().appendingPathComponent("focus").path
    }

    var iCloudFolder: URL {
        if let path = value("QUADRANT_ICLOUD_DIR") { return URL(fileURLWithPath: path, isDirectory: true) }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs/Quadrant", isDirectory: true)
    }

    func timerService(_ settings: Settings) -> StintCLI {
        StintCLI(command: settings.stintCommand, statusFile: stintStatus, zone: clock.zone, environment: childEnvironment())
    }

    func runner(_ settings: Settings) -> FocusRunner {
        FocusRunner(command: focusCommand, timeout: settings.focusCallTimeoutSeconds, environment: childEnvironment())
    }

    /// A workspace that only reads: ids and duplicates are settled by `focus`, never by this process.
    func readingWorkspace() -> Workspace {
        let ws = Workspace(environment: environment, clock: clock, source: "app", stateRoot: stateRoot,
                           kbWriterFactory: { _ in RefusingWriter() }, timerFactory: { self.timerService($0) })
        ws.assignIds = false
        ws.repairDuplicates = false
        return ws
    }

    /// Adds a line to a record file of the stand-in folder (requests, notifications, handoffs).
    func record(_ file: String, _ object: [String: Any]) {
        guard isTest, let folder = standinFolder else { return }
        append(object, to: folder.appendingPathComponent(file))
    }

    /// Adds a line to the record file a variable names (E7, E8, E10), with the time of the injected clock.
    func record(in variable: String, _ object: [String: Any]) {
        guard let path = value(variable) else { return }
        append(object.merging(["time": stamp]) { a, _ in a }, to: URL(fileURLWithPath: path))
    }

    private func append(_ object: [String: Any], to url: URL) {
        guard var line = JSONRead.data(object, pretty: false) else { return }
        line.append(0x0A)
        if let handle = try? FileHandle(forWritingTo: url) {
            handle.seekToEndOfFile()
            handle.write(line)
            try? handle.close()
        } else {
            try? line.write(to: url)
        }
    }
}

/// The app never runs the KB write command itself (AD-07).
struct RefusingWriter: KBWriter {
    func perform(_ request: WriteRequest, board: Board) throws(StoreError) -> WriteResult { throw .writeFailed(errorClass: "appReadsOnly") }
}

/// A serial worker on its own queue, for work that blocks (files, locks, child processes).
actor Worker {
    private let queue: DispatchSerialQueue
    nonisolated var unownedExecutor: UnownedSerialExecutor { queue.asUnownedSerialExecutor() }

    init(_ label: String, qos: DispatchQoS = .userInitiated) { queue = DispatchSerialQueue(label: label, qos: qos) }

    func run<T: Sendable>(_ body: @Sendable () throws -> T) rethrows -> T { try body() }
}

/// The hashes this app's own writes gave: a later change made on the older hash is sent with the
/// newer one, so the user's quick edits in a row never conflict with each other.
final class HashLedger: @unchecked Sendable {
    private let lock = NSLock()
    private var next: [String: String] = [:]

    func add(old: String?, new: String?) {
        guard let old, let new, old != new else { return }
        lock.withLock {
            next[old] = new
            next[new] = nil // never a circle: the newest hash is an end
        }
    }

    func current(_ hash: String) -> String {
        lock.withLock {
            var h = hash
            while let n = next[h] { h = n }
            return h
        }
    }
}

/// The tools of one day plan change, made fresh on the worker (the state store is not shared between threads).
struct DayTools {
    let state: StateStore
    let engine: ArmEngine
    let planner: DayPlanner
    let scheduler: AppScheduler

    init(_ seams: Seams) {
        state = StateStore(root: seams.stateRoot, clock: seams.clock)
        let settings = state.readSettings()
        engine = ArmEngine(state: state, service: seams.timerService(settings), settings: settings, clock: seams.clock, source: "app")
        planner = DayPlanner(state: state, engine: engine, clock: seams.clock)
        scheduler = AppScheduler(engine: engine)
    }
}

/// UI timings (FOC-R67, R68, R70, R72) as signposts, and as lines of `QUADRANT_TIMINGS` in tests.
enum Timing {
    static let signposter = OSSignposterBox()

    static func record(_ name: String, since start: ContinuousClock.Instant, _ seams: Seams) {
        let d = ContinuousClock.now - start
        let ms = Double(d.components.seconds) * 1000 + Double(d.components.attoseconds) / 1e15
        signposter.emit(name, ms)
        guard let path = seams.value("QUADRANT_TIMINGS") else { return }
        let line = Data("{\"name\":\"\(name)\",\"ms\":\(String(format: "%.1f", ms))}\n".utf8)
        if let handle = FileHandle(forWritingAtPath: path) {
            handle.seekToEndOfFile()
            handle.write(line)
            try? handle.close()
        } else {
            try? line.write(to: URL(fileURLWithPath: path))
        }
    }
}
