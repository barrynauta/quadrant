#!/bin/sh
# Builds the fixture of specs/ux/cli/examples/README.md in a fresh folder.
# Usage: tools/fixture.sh <root> <bin-dir>
# <root>/kb is the KB, <root>/state the state folder, <root>/standin the stand-in folder.
set -eu
root="$1"; bin="$2"
rm -rf "$root"; mkdir -p "$root/kb" "$root/state" "$root/standin"
chmod 700 "$root/state"
cat > "$root/kb/boards.json" <<'J'
{"boards": [{"id": "Errands", "title": "Errands"}, {"id": "Garden", "title": "Garden"}, {"id": "Books", "title": "Books"}]}
J
cat > "$root/kb/Errands.md" <<'B'
## This week
- [ ] Draft the trip budget #important (due 2026-12-24) (dur 45m) (added 2026-12-19) <!-- id:7f3k9x2m4q -->
  Compare the two offers first.
  - [x] Get the train prices
  - [ ] Ask about the hotel
  link: https://example.org/offer
  note: Ask before the 23rd.
- [~] Write the release note #urgent (added 2026-12-20) <!-- id:a1b2c3d4e5 -->
- [ ] Pay the invoice #urgent (due 2026-12-18) (added 2026-12-10) <!-- id:m4n5p6q7r8 -->
- [ ] Call the plumber (added 2026-12-20) <!-- id:c2d3e4f5g6 -->
- [ ] Renew the passport #low (due 2027-06-01) (added 2026-12-01) <!-- id:p3q4r5s6t7 -->
B
cat > "$root/kb/Errands-done.md" <<'B'
## This week
- [x] Renew the library card #low (done 2026-12-21T09:12+01:00) <!-- id:q9w8e7r6t5 -->
B
cat > "$root/kb/Garden.md" <<'B'
- [ ] Prune the roses #urgent (due 2026-12-23) (added 2026-12-15) <!-- id:r5s6t7v8w9 -->
B
cat > "$root/kb/Books.md" <<'B'
- [ ] Read the docs #important <!-- id:b7c8d9e0f1 -->
B
cat > "$root/state/settings.json" <<J
{"schema": 1, "backend": "kb", "folder": "$root/kb", "kbWriteCommand": "$bin/kb-write-standin",
 "stintCommand": "$bin/stint-standin", "hiddenBoards": {"kb": ["Books"]}}
J
cat > "$root/state/day.json" <<'J'
{"schema": 1, "entries": [
 {"entryId": "e1", "kind": "task", "taskId": "m4n5p6q7r8", "boardId": "Errands", "title": "Pay the invoice", "date": "2026-12-21", "start": "10:30", "end": "11:00", "arm": "armed"},
 {"entryId": "e2", "kind": "quick", "title": "Lunch", "date": "2026-12-21", "start": "12:00", "end": "12:30", "arm": "unarmed"}
]}
J
cat > "$root/calendar.json" <<'J'
[{"title": "Dentist", "start": "09:00", "end": "09:30", "date": "2026-12-21"}]
J
echo '{"contract": 2}' > "$root/standin/stint-script.json"
chmod 600 "$root/state/settings.json" "$root/state/day.json"
