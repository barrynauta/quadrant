import Foundation
import Testing
@testable import QuadrantCore

/// Exact edges that the mutation run found untested.
@Suite("Edges of the board format") struct FormatEdgeTests {
    let zone = brussels
    func child(_ s: String) -> ChildLine { ChildLine.parse("  " + s) }

    @Test func descriptionsReadBackAsTyped() {
        for text in ["- [ ] a", "- [x] b", "link: c", "note: d", "\\- [ ] e", "\\\\link: f", "\\server\\share", "\\", "plain", "- dash", "link", "\\note"] {
            let line = ChildLine.make(.description(text))
            #expect(ChildLine.parse(line.raw).kind == .description(text), "\(text)")
        }
        #expect(ChildLine.make(.description("\\server")).raw == "  \\server")
        #expect(ChildLine.make(.subtask(Subtask(text: "a", done: true))).raw == "  - [x] a")
        #expect(ChildLine.make(.subtask(Subtask(text: "a", done: false))).raw == "  - [ ] a")
    }

    @Test func byteOrderMarksAreRefused() {
        for mark: [UInt8] in [[0xEF, 0xBB, 0xBF], [0xFE, 0xFF], [0xFF, 0xFE]] {
            #expect(BoardText.decode(Data(mark + Array("- [ ] a".utf8))) == .failure(.byteOrderMark))
        }
        #expect(BoardText.decode(Data([0x61, 0xFF])) == .failure(.invalidUTF8))
    }

    @Test func lineEndsStay() {
        for text in ["a\r\nb\r\n", "a\r\nb", "a\nb\r", "a\r", "a\n", "", "\n"] { #expect(String(decoding: BoardText(parsing: text).encoded(), as: UTF8.self) == text, "\(text.debugDescription)") }
        #expect(BoardText(parsing: "a\nb\r").lines.last == RawLine(text: "b\r", ending: ""))
        #expect(BoardText(parsing: "a\r\nb\r\n").preferredEnding == "\r\n")
    }

    @Test func headingsHaveOneToSixMarksAndASpace() {
        #expect(ParsedBoard.isHeading("# a"))
        #expect(ParsedBoard.isHeading("###### a"))
        #expect(!ParsedBoard.isHeading("####### a"))
        #expect(!ParsedBoard.isHeading("#a"))
        #expect(!ParsedBoard.isHeading("a # b"))
    }

    @Test func keysAndTokensAtTheEndOfALine() throws {
        #expect(TaskLine.isKey(Array("#a-1")[...]))
        for bad in ["#", "a", "#a b", "#a_b", "#\u{E9}", "##"] { #expect(!TaskLine.isKey(Array(bad)[...]), "\(bad)") }
        let spaced = try #require(TaskLine.parse("- [ ] Call   #low  (due 2026-12-24)   <!-- id:c2d3e4f5g6 -->  "))
        #expect(spaced.title == "Call")
        #expect(spaced.quadrantKey == "#low")
        #expect(spaced.due == LocalDate("2026-12-24"))
        #expect(spaced.id == "c2d3e4f5g6")
        let glued = try #require(TaskLine.parse("- [ ] Call<!-- id:c2d3e4f5g6 -->"))
        #expect(glued.id == nil)
        #expect(TaskLine.parse("- [ ] <!-- id:c2d3e4f5g6 -->") == nil)
        let twice = try #require(TaskLine.parse("- [ ] A (due 2026-01-01) (due 2026-01-02) #x #low"))
        #expect(twice.due == LocalDate("2026-01-02"))
        #expect(twice.quadrantKey == "#low")
        #expect(twice.text(zone: zone) == "- [ ] A (due 2026-01-01) (due 2026-01-02) #x #low")
        let via = try #require(TaskLine.parse("- [ ] A (added 2026-12-01 via mail box)"))
        #expect(via.added == LocalDate("2026-12-01"))
        #expect(try #require(TaskLine.parse("- [ ] A (added 2026-12-01 by mail)")).added == nil)
        #expect(try #require(TaskLine.parse("- [x] A (done 7 Dec 2026)")).completedAt(zone: zone) != nil)
        #expect(try #require(TaskLine.parse("- [x] A (done 2026-12-07)")).completedAt(zone: zone) != nil)
    }

    func apply(_ before: String, _ change: (inout TaskItem) -> Void) -> [String] {
        let p = ParsedBoard(text: BoardText(parsing: before))
        let current = p.task(p.blocks[0], boardId: "B", zone: zone)
        var wanted = current
        change(&wanted)
        return BlockWriter.update(p.blocks[0], current: current, wanted: wanted, zone: zone)
    }

    @Test func tokensAreSetAndClearedInPlace() {
        let line = "- [ ] A (due 2026-12-24) (zone north) (dur 30m) (added 2026-12-01)"
        #expect(apply(line) { $0.durationMinutes = 45 } == ["- [ ] A (due 2026-12-24) (zone north) (dur 45m) (added 2026-12-01)"])
        #expect(apply(line) { $0.durationMinutes = nil } == ["- [ ] A (due 2026-12-24) (zone north) (added 2026-12-01)"])
        #expect(apply(line) { $0.added = LocalDate("2026-12-02") } == ["- [ ] A (due 2026-12-24) (zone north) (dur 30m) (added 2026-12-02)"])
        #expect(apply(line) { $0.quadrantKey = "#low" }[0].contains("#low"))
        let done = CompletedAt(date: at("2026-12-21T10:00:00+01:00"), offset: 3600)
        #expect(apply("- [ ] A") { $0.state = .done; $0.completedAt = done } == ["- [x] A (done 2026-12-21T10:00+01:00)"])
        #expect(apply("- [x] A (done 2026-12-21T10:00+01:00)") { $0.title = "B" } == ["- [x] B (done 2026-12-21T10:00+01:00)"])
        #expect(apply("- [x] A (done 2026-12-21T10:00+01:00)") { $0.completedAt = CompletedAt(date: at("2026-12-22T10:00:00+01:00"), offset: 3600) } == ["- [x] A (done 2026-12-22T10:00+01:00)"])
        #expect(apply("- [x] A (done 2026-12-21T10:00+01:00)") { $0.state = .open; $0.completedAt = nil } == ["- [ ] A"])
    }

    @Test func childLinesStayInTheirPlace() {
        let block = "- [ ] A\n  text\n  - [ ] one\n  - [ ] two\n  link: http://a\n  note: n\n"
        #expect(apply(block) { $0.links.append("http://b") } == ["- [ ] A", "  text", "  - [ ] one", "  - [ ] two", "  link: http://a", "  link: http://b", "  note: n"])
        #expect(apply(block) { $0.links = ["http://c"] } == ["- [ ] A", "  text", "  - [ ] one", "  - [ ] two", "  link: http://c", "  note: n"])
        #expect(apply(block) { $0.links = [] } == ["- [ ] A", "  text", "  - [ ] one", "  - [ ] two", "  note: n"])
        #expect(apply(block) { $0.subtasks[1].done = true } == ["- [ ] A", "  text", "  - [ ] one", "  - [x] two", "  link: http://a", "  note: n"])
        #expect(apply(block) { $0.subtasks.append(Subtask(text: "three", done: false)) } == ["- [ ] A", "  text", "  - [ ] one", "  - [ ] two", "  - [ ] three", "  link: http://a", "  note: n"])
        #expect(apply(block) { $0.subtasks.removeFirst() } == ["- [ ] A", "  text", "  - [ ] two", "  link: http://a", "  note: n"])
        #expect(apply(block) { $0.subtasks[0].text = "uno" } == ["- [ ] A", "  text", "  - [ ] uno", "  - [ ] two", "  link: http://a", "  note: n"])
        #expect(apply(block) { $0.description = ["new", "lines"] } == ["- [ ] A", "  new", "  lines", "  - [ ] one", "  - [ ] two", "  link: http://a", "  note: n"])
        #expect(apply("- [ ] A\n  note: n\n") { $0.links = ["http://a"] } == ["- [ ] A", "  link: http://a", "  note: n"])
        #expect(apply("- [ ] A\n  text\n") { $0.links = ["http://a"] } == ["- [ ] A", "  text", "  link: http://a"])
        #expect(apply("- [ ] A\n  note: n\n") { $0.subtasks = [Subtask(text: "s", done: false)] } == ["- [ ] A", "  - [ ] s", "  note: n"])
    }

    @Test func aNewDoneTaskHoldsItsTime() {
        var t = TaskItem(id: "c2d3e4f5g6", title: "A", boardId: "B")
        t.completedAt = CompletedAt(date: at("2026-12-21T10:00:00+01:00"), offset: 3600)
        #expect(BlockWriter.newBlock(t, zone: zone) == ["- [ ] A <!-- id:c2d3e4f5g6 -->"])
        t.state = .done
        #expect(BlockWriter.newBlock(t, zone: zone) == ["- [x] A (done 2026-12-21T10:00+01:00) <!-- id:c2d3e4f5g6 -->"])
    }

    @Test func sectionsEndBeforeTheNextHeadingOfTheirLevel() {
        let text = BoardText(parsing: "# Top\n## A\n- [ ] a\n### Sub\n- [ ] s\n\n\n## B\n- [ ] b\n")
        #expect(text.endOfSection(heading: "## A") == 5)
        #expect(text.endOfSection(heading: "### Sub") == 5)
        #expect(text.endOfSection(heading: "## B") == 9)
        #expect(text.endOfSection(heading: "# Top") == 9)
        #expect(text.endOfSection(heading: "## C") == nil)
        #expect(BoardText(parsing: "## A\n\n## B\n").endOfSection(heading: "## A") == 1)
    }

    @Test func aMissingLastLineEndStaysMissing() {
        var text = BoardText(parsing: "- [ ] a\n- [ ] b")
        text.remove(ParsedBoard(text: text).blocks[1])
        #expect(String(decoding: text.encoded(), as: UTF8.self) == "- [ ] a")
        text.append(["- [ ] c"])
        #expect(String(decoding: text.encoded(), as: UTF8.self) == "- [ ] a\n- [ ] c")
        text.insert(["- [ ] z"], at: 0)
        #expect(String(decoding: text.encoded(), as: UTF8.self) == "- [ ] z\n- [ ] a\n- [ ] c")
        var ended = BoardText(parsing: "- [ ] a\n- [ ] b\n")
        ended.remove(ParsedBoard(text: ended).blocks[1])
        #expect(String(decoding: ended.encoded(), as: UTF8.self) == "- [ ] a\n")
    }
}

@Suite("Edges of dates and JSON") struct BasicsEdgeTests {
    @Test func theCalendarIsRight() {
        for (day, ok) in [("2024-02-29", true), ("2026-02-29", false), ("2000-02-29", true), ("1900-02-29", false), ("2026-04-31", false), ("2026-12-31", true), ("2026-13-01", false), ("2026-01-00", false)] {
            #expect((LocalDate(day) != nil) == ok, "\(day)")
        }
        #expect(LocalDate("1970-01-01")!.dayNumber == 0)
        #expect(LocalDate("0000-03-01")!.dayNumber == -719_468)
        #expect(LocalDate("0000-01-01")!.dayNumber == -719_528)
        for n in [-719_528, -719_469, -719_468, -1, 0, 59, 11_016, 20_800] { #expect(LocalDate(dayNumber: n).dayNumber == n) }
        for d in ["2026-01-31", "2026-02-28", "2026-03-01", "2026-10-31", "2026-12-31"] { #expect(LocalDate(dayNumber: LocalDate(d)!.dayNumber).description == d) }
        #expect(LocalDate("2026-12-21")!.isoWeekday == 1)
        #expect(LocalDate("2026-12-27")!.isoWeekday == 7)
        #expect(LocalDate("1969-12-28")!.isoWeekday == 7)
        #expect(LocalDate("1969-12-29")!.isoWeekday == 1)
    }

    @Test func isoTimesAreReadExactly() {
        #expect(TimeMath.parseISO("2026-12-21T10:00:00.25Z")!.date.timeIntervalSince1970 == TimeMath.parseISO("2026-12-21T10:00Z")!.date.timeIntervalSince1970 + 0.25)
        #expect(TimeMath.parseISO("2026-12-21 10:00:07+0130")!.offset == 5400)
        #expect(TimeMath.parseISO("2026-12-21T10:00-02")!.offset == -7200)
        for bad in ["2026-12-21X10:00Z", "2026-12-21T10:00", "2026-12-21T24:00Z", "2026-12-21T10:60Z", "2026-12-21T10:00*01:00", "2026-12-21T10:00Zx", "2026-12-21T10:00:00.", "2026-12-21T1"] {
            #expect(TimeMath.parseISO(bad) == nil, "\(bad)")
        }
    }

    @Test func theFirstOfARepeatedHourIsTaken() {
        let d = LocalDate("2026-10-25")!
        #expect(TimeMath.instant(d, minute: 150, in: brussels) == at("2026-10-25T02:30:00+02:00"))
        #expect(TimeMath.instant(d, minute: 210, in: brussels) == at("2026-10-25T03:30:00+01:00"))
    }

    @Test func jsonIsWrittenExactly() {
        let v = JSONValue.object([("a", .bool(true)), ("b", .bool(false)), ("c", .string("x\u{1}\u{2028}\u{2029} y\"\\"))])
        #expect(v.compact().hasPrefix(#"{"a":true,"b":false,"c":""#))
        for raw in ["\u{1}", "\u{2028}", "\u{2029}"] { #expect(!v.compact().contains(raw)) }
        #expect(JSONValue.string(" ").compact() == "\" \"")
        #expect(JSONValue.int(1) != .int(2))
        #expect(JSONValue.int(1) == .int(1))
        #expect(OrderedJSON.parse(Data(#"{ "a" : { } , "b" : [ ] , "c" : [ -1 , 2 ] }"#.utf8))?.compact() == #"{"a":{},"b":[],"c":[-1,2]}"#)
    }
}
