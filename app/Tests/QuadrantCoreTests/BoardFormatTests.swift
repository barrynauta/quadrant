import Foundation
import Testing
@testable import QuadrantCore

let brussels = TimeZone(identifier: "Europe/Brussels")!

let exampleBoard = """
## This week
- [ ] Draft the trip budget #important (due 2026-12-24) (dur 45m) (added 2026-12-19) <!-- id:7f3k9x2m4q -->
  Compare the two offers first.
  - [x] Get the train prices
  - [ ] Ask about the hotel
  link: https://example.org/offer
  note: Ask before the 23rd.
- [~] Write the release note #urgent (added 2026-12-20) <!-- id:a1b2c3d4e5 -->
- [x] Renew the library card #low (done 2026-12-21T09:12+01:00) <!-- id:q9w8e7r6t5 -->

"""

func at(_ iso: String) -> Date { TimeMath.parseISO(iso)!.date }

@Suite("I3 board format")
struct BoardFormatTests {
    @Test("I3 hash fixtures (5.3)")
    func hashFixtures() {
        let parsed = ParsedBoard(text: BoardText(parsing: exampleBoard))
        #expect(parsed.blocks.count == 3)
        let draft = parsed.task(parsed.blocks[0], boardId: "Errands", zone: brussels)
        #expect(draft.hash == "527431672bf8843e26c9dcdba6978007760d2181e95025d73487b135a1b8580c")
        #expect(draft.subtasks.count == 2)
        #expect(draft.description == ["Compare the two offers first."])
        #expect(draft.durationMinutes == 45)
        let note = parsed.task(parsed.blocks[1], boardId: "Errands", zone: brussels)
        #expect(note.hash == "3931b6d265e506a96567394f547697d8f3a87bc2f9627035890464c19159e021")
        #expect(note.state == .inProgress)
        let done = parsed.task(parsed.blocks[2], boardId: "Errands", zone: brussels)
        #expect(done.completedAt?.iso == "2026-12-21T09:12:00+01:00")
    }

    @Test("Example hashes of the CLI transcripts: add, done, restore, move")
    func transcriptHashes() {
        let add = TaskItem(id: "h2j3k4m5n6", title: "Book the train", due: LocalDate("2026-12-22"), durationMinutes: 45,
                           quadrantKey: "#important", added: LocalDate("2026-12-21"))
        #expect(TaskHash.of(lines: BlockWriter.newBlock(add, zone: brussels)) == "da811a66a2f7360d2e9a9f7a57ca911881b70e309226e567a048f5d3151249c3")

        let invoiceLine = "- [ ] Pay the invoice #urgent (due 2026-12-18) (added 2026-12-10) <!-- id:m4n5p6q7r8 -->"
        let board = ParsedBoard(text: BoardText(parsing: invoiceLine + "\n"))
        let current = board.task(board.blocks[0], boardId: "Errands", zone: brussels)
        var wanted = current
        wanted.state = .done
        wanted.completedAt = CompletedAt(date: at("2026-12-21T10:00:00+01:00"), offset: 3600)
        let doneLines = BlockWriter.update(board.blocks[0], current: current, wanted: wanted, zone: brussels)
        #expect(TaskHash.of(lines: doneLines) == "c68aa9c208a5c1ccf2eb52b60d3f03ea66c7bbe57868a8f2165e9fbcd6aaf389")

        let lib = ParsedBoard(text: BoardText(parsing: "- [x] Renew the library card #low (done 2026-12-21T09:12+01:00) <!-- id:q9w8e7r6t5 -->\n"))
        let libTask = lib.task(lib.blocks[0], boardId: "Errands", zone: brussels)
        var reopened = libTask
        reopened.state = .open
        reopened.completedAt = nil
        #expect(TaskHash.of(lines: BlockWriter.update(lib.blocks[0], current: libTask, wanted: reopened, zone: brussels)) == "d585df41947141fe511054f025becff34967bf264c5a15933a4caf5b34873828")

        let plumber = ParsedBoard(text: BoardText(parsing: "- [ ] Call the plumber (added 2026-12-20) <!-- id:c2d3e4f5g6 -->\n"))
        let plumberTask = plumber.task(plumber.blocks[0], boardId: "Errands", zone: brussels)
        var moved = plumberTask
        moved.quadrantKey = "#important"
        #expect(TaskHash.of(lines: BlockWriter.update(plumber.blocks[0], current: plumberTask, wanted: moved, zone: brussels)) == "b31c9d9c6f592aa1a06954254b71e97b1f3db1c60ef8ea4383f9ff182726944e")
    }

    @Test("Version 0 lines read (AD-04, US-35 AC3, AC4)")
    func version0() {
        let p = ParsedBoard(text: BoardText(parsing: "- [ ] Call the plumber (added 2026-12-01 via phone) #urgent (due 2026-12-30)\n- [x] Renew the library card (done 7 Dec 2026) <!-- id:q9w8e7r6t5 -->\n"))
        let t = p.task(p.blocks[0], boardId: "E", zone: brussels)
        #expect(t.title == "Call the plumber")
        #expect(t.quadrantKey == "#urgent")
        #expect(t.due == LocalDate("2026-12-30"))
        #expect(t.added == LocalDate("2026-12-01"))
        let d = p.task(p.blocks[1], boardId: "E", zone: brussels)
        #expect(d.completedAt?.iso == "2026-12-07T00:00:00+01:00")
    }

    @Test("Escaped title tokens round trip (US-39 AC7, AC8)")
    func escapes() {
        let t = TaskItem(id: "7f3k9x2m4q", title: "Read chapter (due 2026-01-01)", added: LocalDate("2026-12-21"))
        let lines = BlockWriter.newBlock(t, zone: brussels)
        #expect(lines[0].contains("\\(due 2026-01-01)"))
        let back = ParsedBoard(text: BoardText(parsing: lines.joined(separator: "\n")))
        let task = back.task(back.blocks[0], boardId: "E", zone: brussels)
        #expect(task.title == "Read chapter (due 2026-01-01)")
        #expect(task.due == nil)
        let k = TaskItem(title: "Ask about #urgent")
        let kb = ParsedBoard(text: BoardText(parsing: BlockWriter.newBlock(k, zone: brussels).joined(separator: "\n")))
        let kt = kb.task(kb.blocks[0], boardId: "E", zone: brussels)
        #expect(kt.title == "Ask about #urgent")
        #expect(kt.quadrantKey == nil)
    }

    @Test("Description lines that look like subtasks are escaped (US-39 AC6)")
    func descriptionEscape() {
        let t = TaskItem(title: "Plan the party", description: ["- [ ] Fake task #urgent", "Second line"])
        let lines = BlockWriter.newBlock(t, zone: brussels)
        let parsed = ParsedBoard(text: BoardText(parsing: (["- [ ] A", "- [ ] B"] + lines).joined(separator: "\n") + "\n"))
        #expect(parsed.blocks.count == 3)
        let task = parsed.task(parsed.blocks[2], boardId: "E", zone: brussels)
        #expect(task.description == ["- [ ] Fake task #urgent", "Second line"])
        #expect(task.subtasks.isEmpty)
    }

    @Test("Unknown tokens and child lines keep their place (US-45 AC3, AC4, US-41 AC11)")
    func unknownKept() {
        let src = "- [ ] Fix the gate #low (prio 2) (due 2026-12-30) <!-- id:7f3k9x2m4q -->\n  estimate: 3h\n  note: ask Bob\n"
        let p = ParsedBoard(text: BoardText(parsing: src))
        let cur = p.task(p.blocks[0], boardId: "E", zone: brussels)
        var w = cur
        w.due = LocalDate("2027-01-05")
        w.notes.append("call first")
        let out = BlockWriter.update(p.blocks[0], current: cur, wanted: w, zone: brussels)
        #expect(out == ["- [ ] Fix the gate #low (prio 2) (due 2027-01-05) <!-- id:7f3k9x2m4q -->", "  estimate: 3h", "  note: ask Bob", "  note: call first"])
        let two = ParsedBoard(text: BoardText(parsing: "- [ ] Fix the gate #low #urgent <!-- id:7f3k9x2m4q -->\n"))
        #expect(two.task(two.blocks[0], boardId: "E", zone: brussels).quadrantKey == "#urgent")
    }

    @Test("CRLF and no final newline are kept (US-45 AC8)")
    func crlf() {
        let data = Data("## A\r\n- [ ] X <!-- id:7f3k9x2m4q -->\r\n- [ ] Y <!-- id:a1b2c3d4e5 -->".utf8)
        guard case .success(var text) = BoardText.decode(data) else { Issue.record("decode"); return }
        #expect(text.encoded() == data)
        let p = ParsedBoard(text: text)
        text.replace(p.blocks[1], with: ["- [ ] Z <!-- id:a1b2c3d4e5 -->"])
        #expect(String(decoding: text.encoded(), as: UTF8.self) == "## A\r\n- [ ] X <!-- id:7f3k9x2m4q -->\r\n- [ ] Z <!-- id:a1b2c3d4e5 -->")
        #expect(BoardText.decode(Data([0xEF, 0xBB, 0xBF, 0x41])) == .failure(.byteOrderMark))
        #expect(BoardText.decode(Data([0x41, 0xFF, 0xFE, 0x41])) == .failure(.invalidUTF8))
    }

    @Test("Unreadable task lines are reported with their line number (US-45 AC2)")
    func unreadableLine() {
        let p = ParsedBoard(text: BoardText(parsing: "## This week\n\nRemember the bins.\n- [?] odd line\n- [ ] X\n"))
        #expect(p.unreadableLines == [4])
        #expect(p.blocks.count == 1)
    }

    @Test("Ids and dates")
    func idsAndDates() {
        let id = TaskID.make()
        #expect(TaskID.isValid(id))
        #expect(!TaskID.isValid("ABC"))
        #expect(TaskID.isValidPrefix("7f3k"))
        #expect(!TaskID.isValidPrefix("7f3"))
        #expect(LocalDate("2026-02-30") == nil)
        #expect(LocalDate("2026-12-21")!.isoWeekday == 1)
        #expect(LocalDate("2026-12-21")!.adding(days: 30).description == "2027-01-20")
        #expect(TimeMath.parseHHMM("25:00") == nil)
    }
}

// Operator patch CR-02 step 2: the KB block ids of kb-write todo_ids.py.
@Suite struct BlockIdTests {
    @Test func testBlockIdIsReadAndHiddenFromTitle() {
        let line = TaskLine.parse("- [ ] Learn the handgun choke (added 18 Nov 2026 via phone) #followup ^t-20261118-heqv")!
        #expect(line.id == "^t-20261118-heqv")
        #expect(line.quadrantKey == "#followup")
        #expect(!(line.title.contains("^t-")))
        #expect(line.title == "Learn the handgun choke")
    }

    @Test func testBlockIdBeforeADoneStamp() {
        let line = TaskLine.parse("- [x] Renew the card #low ^t-20261201-ab12 (done 23 Dec 2026)")!
        #expect(line.id == "^t-20261201-ab12")
        #expect(line.quadrantKey == "#low")
        #expect(line.title == "Renew the card")
    }

    @Test func testBlockIdIsWrittenBackInItsOwnForm() {
        let line = TaskLine.parse("- [ ] Call the bank #urgent ^t-20261223-0a9z")!
        #expect(line.text(zone: .gmt) == "- [ ] Call the bank #urgent ^t-20261223-0a9z")
    }

    @Test func testValidity() {
        #expect(TaskID.isValid("^t-20261223-0a9z"))
        #expect(!(TaskID.isValid("^t-2026122-0a9z")))
        #expect(!(TaskID.isValid("^t-20261223-0A9Z")))
        #expect(TaskID.isBlockId(TaskID.makeBlockId()))
        #expect(TaskID.isValid("7f3k9x2m4q"))
    }

    @Test func testAWordThatOnlyLooksLikeAnIdStaysInTheTitle() {
        let line = TaskLine.parse("- [ ] Read x^t-20261223-0a9z notes #low")!
        #expect(line.id == nil)
    }
}

// Operator patch CR-02 step 2b: a leading date is the due date.
@Suite struct LeadDateTests {
    let today = LocalDate("2026-12-23")!

    @Test func weekdayPicksTheYear() {
        #expect(LeadDate.parse("Mon 4 Jan: call Dummy", today: today)?.date == LocalDate("2027-01-04"))
        #expect(LeadDate.parse("Thu 19 Nov: look at bjjflow", today: today)?.date == LocalDate("2026-11-19"))
        #expect(LeadDate.parse("Mon 4 Jan: call Dummy", today: today)?.rest == "call Dummy")
        // a wrong weekday does not move the date a year
        #expect(LeadDate.parse("Mon 29 Dec: check reply", today: today)?.date == LocalDate("2026-12-29"))
    }

    @Test func explicitYear() {
        #expect(LeadDate.parse("Sun 28 Feb 2027: Garden check", today: today)?.date == LocalDate("2027-02-28"))
    }

    @Test func notADate() {
        #expect(LeadDate.parse("Note: call Dummy", today: today) == nil)
        #expect(LeadDate.parse("This week: call Dummy", today: today) == nil)
        #expect(LeadDate.parse("Mon 4 Jan call Dummy", today: today) == nil)
    }

    @Test func dueTokenWinsAndTitleLosesTheDate() {
        let text = BoardText(parsing: "- [ ] Mon 4 Jan: call Dummy #low (due 2027-01-05) ^t-20261201-aaaa\n- [ ] Wed 30 Dec: plain #low\n")
        let parsed = ParsedBoard(text: text)
        let a = parsed.task(parsed.blocks[0], boardId: "w", zone: brussels)
        let b = parsed.task(parsed.blocks[1], boardId: "w", zone: brussels)
        #expect(a.title == "call Dummy" && a.due == LocalDate("2027-01-05"))
        #expect(b.title == "plain" && b.due != nil)
    }
}

// Operator patch (Barry, 23 Dec 2026): the folder Claude Code starts in is a setting; default the backend folder.
@Suite("Handoff folder setting") struct HandoffFolderTests {
    @Test func theBackendFolderIsTheDefaultAndTheSettingWins() {
        #expect(Settings(raw: ["folder": "/tmp/kb"]).handoffStart == "/tmp/kb")
        #expect(Settings(raw: ["folder": "/tmp/kb", "handoffFolder": "/tmp/work"]).handoffStart == "/tmp/work")
        #expect(Settings(raw: [:]).handoffStart == NSHomeDirectory())
    }
}
