import Foundation
import Testing
@testable import QuadrantCore

@Test(.enabled(if: ProcessInfo.processInfo.environment["PERF_PROBE"] != nil)) func perfProbe() throws {
    var lines = ["## Done"]
    for n in 0..<20000 { lines.append("- [x] Old task \(n) #low (done 2026-01-1\(n % 10)T09:12+01:00) <!-- id:\(String(format: "%010d", n).replacingOccurrences(of: "1", with: "z")) -->") }
    let text = lines.joined(separator: "\n") + "\n"
    var t = Date()
    let bt = BoardText(parsing: text)
    print("BoardText", Date().timeIntervalSince(t)); t = Date()
    let parsed = ParsedBoard(text: bt)
    print("ParsedBoard", Date().timeIntervalSince(t)); t = Date()
    let tasks = parsed.blocks.compactMap { parsed.task($0, boardId: "B", zone: brussels) }
    print("tasks", tasks.count, Date().timeIntervalSince(t)); t = Date()
    _ = tasks.map { TaskHash.of(lines: [$0.title]) }
    print("hash", Date().timeIntervalSince(t))
}
