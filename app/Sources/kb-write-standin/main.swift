import Foundation
import QuadrantCore
import QuadrantSystem

// A stand-in for the KB write command (I5, E2): reads one JSON request on stdin, applies it to the
// board files of the KB with the shared engine, answers JSON on stdout and exits with the I5 code.
// `kb-script.json` in STANDIN_DIR plays the KB gate (quarantine words, text changes) and faults.
// Every request is logged to `kb-requests.jsonl`. The KB folder: KB_DIR, else the backend folder of
// settings.json in QUADRANT_STATE_DIR, else the current folder.

let env = ProcessInfo.processInfo.environment
let standin = URL(fileURLWithPath: env["STANDIN_DIR"] ?? FileManager.default.currentDirectoryPath, isDirectory: true)
let clock = ClockFactory.make(environment: env)
let input = FileHandle.standardInput.readDataToEndOfFile()
let script = (try? Data(contentsOf: standin.appendingPathComponent("kb-script.json"))).flatMap { JSONRead.object($0) } ?? [:]

func log(_ outcome: String) {
    var o: [String: Any] = JSONRead.object(input) ?? [:]
    o["fields"] = nil // ids and classes only, never task text
    o["outcome"] = outcome
    o["t"] = TimeMath.iso(clock.now, in: clock.zone)
    guard let data = JSONRead.data(o, pretty: false) else { return }
    let url = standin.appendingPathComponent("kb-requests.jsonl")
    let line = data + Data("\n".utf8)
    if let h = try? FileHandle(forWritingTo: url) { h.seekToEndOfFile(); h.write(line); try? h.close() } else { try? line.write(to: url) }
}

func answer(_ code: Int32, _ object: JSONValue? = nil, errorClass: String? = nil) -> Never {
    log(errorClass ?? (code == 0 ? "ok" : "exit\(code)"))
    if let object { FileHandle.standardOutput.write(Data((object.compact() + "\n").utf8)) }
    if let errorClass { FileHandle.standardError.write(Data((errorClass + "\n").utf8)) }
    exit(code)
}

guard let object = JSONRead.object(input), var request = WriteRequest(json: object) else { answer(4, .object([("field", .string("request"))]), errorClass: "invalid") }

if let delay = JSONRead.double(script, "delaySeconds"), delay > 0 { Thread.sleep(forTimeInterval: delay) }
if let fault = JSONRead.string(script, "fail") { answer(5, errorClass: fault) }

// the gate: quarantine on a listed word, or replace text
let text = ((request.fields["title"] as? String) ?? "") + "\n" + ((request.fields["description"] as? [String]) ?? []).joined(separator: "\n")
for word in (script["quarantineWords"] as? [String]) ?? [] where text.lowercased().contains(word.lowercased()) {
    answer(6, .object([("class", .string("quarantined"))]))
}
var gateChanged = false
if let replace = script["replace"] as? [String: String], let title = request.fields["title"] as? String {
    var t = title
    for (from, to) in replace { t = t.replacingOccurrences(of: from, with: to) }
    if t != title { request.fields["title"] = t; gateChanged = true }
}

let kbFolder: URL = {
    if let d = env["KB_DIR"] { return URL(fileURLWithPath: d, isDirectory: true) }
    let state = StateStore(root: StateStore.defaultRoot(environment: env), clock: clock)
    if let f = state.readSettings().folder { return URL(fileURLWithPath: f, isDirectory: true) }
    return URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
}()

let boards: [Board]
do {
    boards = try BoardCatalog(kind: .kb, folder: kbFolder).list(settings: Settings(), now: clock.now).boards
} catch {
    answer(5, errorClass: "boardsListUnreadable")
}
if request.op == .addBoard {
    // a knowledge base keeps its own list: the entry goes at the end of boards.json, with an empty file next to it
    let list = kbFolder.appendingPathComponent("boards.json")
    let title = (request.fields["title"] as? String) ?? ""
    guard !title.isEmpty else { answer(4, .object([("field", .string("title"))]), errorClass: "invalid") }
    guard let data = try? Data(contentsOf: list), case .object(var pairs)? = OrderedJSON.parse(data) else { answer(5, errorClass: "boardsListUnreadable") }
    let entry = JSONValue.object([("id", .string(title)), ("title", .string(title))])
    if let at = pairs.firstIndex(where: { $0.0 == "boards" }), case .array(let items) = pairs[at].1 { pairs[at].1 = .array(items + [entry]) } else { pairs.append((title, entry)) }
    let file = kbFolder.appendingPathComponent(title + ".md")
    guard !FileManager.default.fileExists(atPath: file.path) else { answer(4, .object([("field", .string("title")), ("reason", .string("taken"))]), errorClass: "invalid") }
    guard (try? Data().write(to: file)) != nil, (try? Data(JSONValue.object(pairs).compact().utf8).write(to: list, options: .atomic)) != nil else { answer(5, errorClass: "writeFailed") }
    answer(0, .object([("board", .object([("id", .string(title)), ("title", .string(title))]))]))
}

let engine = BoardEngine(boards: boards, zone: clock.zone, now: { clock.now }, writer: FileWriter(), lockWait: 0.5)
do {
    let result = try engine.perform(request)
    if request.op == .deleteBoard {
        let list = kbFolder.appendingPathComponent("boards.json")
        if let data = try? Data(contentsOf: list), case .object(var pairs)? = OrderedJSON.parse(data) {
            if let at = pairs.firstIndex(where: { $0.0 == "boards" }), case .array(let items) = pairs[at].1 {
                pairs[at].1 = .array(items.filter { $0["id"] != .string(request.board) })
            } else { pairs.removeAll { $0.0 == request.board } }
            try? Data(JSONValue.object(pairs).compact().utf8).write(to: list, options: .atomic)
        }
    }
    answer(0, .object([("task", result.task.map { $0.json() } ?? .null), ("gate", .string(gateChanged ? "changed" : "unchanged")),
                       ("ids", .strings(result.ids)), ("unchanged", .bool(result.unchanged))]))
} catch {
    switch error {
    case .notFound, .boardNotFound: answer(2, errorClass: "notFound")
    case .conflict(_, let hash, _): answer(3, .object([("hash", .string(hash))]), errorClass: "conflict")
    case .invalid("openTasks", let n): answer(4, .object([("field", .string("openTasks")), ("open", .int(Int(n) ?? 1))]), errorClass: "invalid")
    case .invalid(let field, _): answer(4, .object([("field", .string(field))]), errorClass: "invalid")
    case .quarantined: answer(6, errorClass: "quarantined")
    case .busy: answer(5, errorClass: "busy")
    case .newerVersion: answer(5, errorClass: "newerVersion")
    case .unreadable: answer(5, errorClass: "unreadable")
    case .writeFailed(let c): answer(5, errorClass: c)
    default: answer(5, errorClass: "writeFailed")
    }
}
