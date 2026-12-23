import Foundation
import QuadrantCore

// A stand-in for Stint (E2): plays contract v1 or v2 from `stint-script.json` in STANDIN_DIR,
// logs every request to `stint-requests.jsonl` and rewrites the status file on an accepted
// start, retime or stop. The format of the script is in docs/FILE-FORMAT.md.

let env = ProcessInfo.processInfo.environment
let dir = URL(fileURLWithPath: env["STANDIN_DIR"] ?? FileManager.default.currentDirectoryPath, isDirectory: true)
let statusURL = env["QUADRANT_STINT_STATUS"].map { URL(fileURLWithPath: $0) } ?? dir.appendingPathComponent("status.json")
let clock = ClockFactory.make(environment: env)
let args = Array(CommandLine.arguments.dropFirst())
let script = (try? Data(contentsOf: dir.appendingPathComponent("stint-script.json"))).flatMap { JSONRead.object($0) } ?? [:]
let contract = JSONRead.int(script, "contract") ?? 2

func logRequest(_ answer: String) {
    let line = JSONValue.object([("t", .string(TimeMath.iso(clock.now, in: clock.zone))), ("args", .strings(args)), ("answer", .string(answer))]).compact() + "\n"
    let url = dir.appendingPathComponent("stint-requests.jsonl")
    if let h = try? FileHandle(forWritingTo: url) {
        h.seekToEndOfFile(); h.write(Data(line.utf8)); try? h.close()
    } else {
        try? Data(line.utf8).write(to: url)
    }
}

func option(_ name: String) -> String? {
    guard let i = args.firstIndex(of: name), i + 1 < args.count, !(args.prefix(i).contains("--")) else { return nil }
    return args[i + 1]
}

func readStatus() -> [String: Any] {
    (try? Data(contentsOf: statusURL)).flatMap { JSONRead.object($0) } ?? [:]
}

func writeStatus(_ object: [String: Any]) {
    var o = object
    o["updated"] = TimeMath.iso(clock.now, in: clock.zone)
    if contract >= 2 { o["contract"] = contract }
    if let data = JSONRead.data(o, pretty: true) {
        try? FileManager.default.createDirectory(at: statusURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: statusURL, options: .atomic)
    }
}

func finish(_ code: Int32, _ message: String = "", answer: String) -> Never {
    logRequest(answer)
    if !message.isEmpty { FileHandle.standardError.write(Data((message + "\n").utf8)) }
    exit(code)
}

let verb = args.first ?? ""
if verb == "--version" {
    logRequest("version")
    print("stint 1.0.0 (contract \(contract))")
    exit(0)
}
if verb == "status" {
    logRequest("status")
    FileHandle.standardOutput.write((try? Data(contentsOf: statusURL)) ?? Data("{}".utf8))
    exit(0)
}

// A scripted answer for this verb: accept, refuse, refuseActive, fail, hang; optional message, exit, delaySeconds.
let plan = script[verb] as? [String: Any] ?? [:]
if let delay = JSONRead.double(plan, "delaySeconds"), delay > 0 { Thread.sleep(forTimeInterval: delay) }
let answer = JSONRead.string(plan, "answer") ?? "accept"
let message = JSONRead.string(plan, "message")
switch answer {
case "hang": Thread.sleep(forTimeInterval: 30); finish(0, answer: "hang")
case "refuse": finish(1, message ?? "refused", answer: "refuse")
case "refuseActive": finish(2, message ?? "a timer is already running", answer: "refuseActive")
case "fail": finish(Int32(JSONRead.int(plan, "exit") ?? 3), message ?? "failed", answer: "fail")
default: break
}

let status = readStatus()
let running: Bool = {
    guard (status["state"] as? String) == "running" else { return (status["state"] as? String) == "paused" }
    guard let ends = (status["ends"] as? String).flatMap({ TimeMath.parseISO($0)?.date }) else { return true }
    return ends > clock.now
}()

switch verb {
case "start":
    if running { finish(2, "a timer is already running", answer: "refuseActive") }
    let until = option("--until")
    let breakUntil = contract >= 2 ? option("--break-until") : nil
    // like the real Stint (ISO8601DateFormatter): a time without seconds is a usage error (23 Dec 2026)
    for t in [until, breakUntil].compactMap(\.self) where ISO8601DateFormatter().date(from: t) == nil {
        finish(1, "--until must be an ISO 8601 time or HH:mm", answer: "refuse")
    }
    var title: String?
    if let dash = args.firstIndex(of: "--"), dash + 1 < args.count { title = args[(dash + 1)...].joined(separator: " ") }
    var o: [String: Any] = ["state": "running", "phase": until == nil ? "break" : "focus", "ends": (until ?? breakUntil) as Any? ?? NSNull(),
                            "from": option("--from") ?? NSNull(), "task": title ?? NSNull(),
                            "started": TimeMath.iso(clock.now, in: clock.zone)]
    if contract >= 2 { o["ref"] = option("--ref") ?? NSNull(); o["breakUntil"] = breakUntil ?? NSNull() }
    writeStatus(o)
    finish(0, answer: "accept")
case "retime":
    guard contract >= 2 else { finish(1, "unknown command retime", answer: "refuse") }
    guard running else { finish(1, "no timer runs", answer: "refuse") }
    var o = status
    o["ends"] = option("--until") ?? (o["ends"] ?? NSNull())
    o["breakUntil"] = option("--break-until") ?? NSNull()
    writeStatus(o)
    finish(0, answer: "accept")
case "stop":
    var o = status
    o["state"] = "idle"
    for k in ["phase", "ends", "ref", "from", "task", "started", "breakUntil"] { o[k] = NSNull() }
    writeStatus(o)
    finish(0, answer: "accept")
default:
    finish(1, "unknown command \(verb)", answer: "refuse")
}
