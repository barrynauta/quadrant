"""Reader and writer for board files (ARCHITECTURE I3), written from the grammar.
Used by the KB write stand-in and by the assertions. Never imports the app."""
import datetime as dt
import hashlib
import json
import os
import re
import secrets

ALPHABET = "0123456789abcdefghjkmnpqrstvwxyz"
ID_RE = re.compile(r"[0-9a-hjkmnp-tv-z]{10}")
TASK_RE = re.compile(r"^- \[([ ~x])\] (.*)$")
ID_MARK = re.compile(r"\s*<!-- id:([0-9a-hjkmnp-tv-z]{10}) -->\s*$")
TOKEN = re.compile(r"\s+(#[A-Za-z0-9-]+|\((?:[a-z]+) [^()]*\))$")
STATES = {" ": "open", "~": "in_progress", "x": "done"}
MARKS = {v: k for k, v in STATES.items()}
MONTHS = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()


def new_id():
    return "".join(secrets.choice(ALPHABET) for _ in range(10))


def read_lines(path):
    """Lines with their endings kept."""
    with open(path, "rb") as f:
        return f.read().decode("utf-8", "replace").splitlines(keepends=True)


def body(line):
    return line.rstrip("\r\n")


def blocks(lines):
    """[(start, end)] of task blocks."""
    out, i = [], 0
    while i < len(lines):
        if TASK_RE.match(body(lines[i])):
            j = i + 1
            while j < len(lines) and lines[j].startswith("  ") and body(lines[j]).strip():
                j += 1
            out.append((i, j))
            i = j
        else:
            i += 1
    return out


def block_hash(block_lines):
    data = "".join(body(l) + "\n" for l in block_lines)
    return hashlib.sha256(data.encode()).hexdigest()


def split_line(line):
    """state, title, tokens, id"""
    m = TASK_RE.match(body(line))
    state, rest = STATES[m.group(1)], m.group(2)
    tid = None
    mm = ID_MARK.search(rest)
    if mm:
        tid, rest = mm.group(1), rest[: mm.start()]
    rest = rest.rstrip()
    tokens = []
    while True:
        t = TOKEN.search(rest)
        if not t:
            break
        tokens.insert(0, t.group(1))
        rest = rest[: t.start()]
    return state, rest, tokens, tid


def unescape(title):
    return re.sub(r"\\(?=[#(])", "", title)


def escape_title(title):
    """Backslash before tokens at the end that would read as fields."""
    rest, tail = title, ""
    while True:
        m = re.search(r"(\s+)(#[A-Za-z0-9-]+|\((?:due|dur|added|done) [^()]*\))$", rest)
        if not m:
            return rest + tail
        tail = m.group(1) + "\\" + m.group(2) + tail
        rest = rest[: m.start()]


def done_iso(token):
    inner = token[6:-1]
    m = re.match(r"(\d{1,2}) (\w{3}) (\d{4})$", inner)
    if m:
        d = dt.datetime(int(m.group(3)), MONTHS.index(m.group(2)) + 1, int(m.group(1))).astimezone()
        return d.isoformat(timespec="seconds")
    try:
        return dt.datetime.fromisoformat(inner).isoformat(timespec="seconds")
    except ValueError:
        return None


def parse_block(blk, board=None):
    state, title, tokens, tid = split_line(blk[0])
    t = {"id": tid, "title": unescape(title), "description": [], "due": None,
         "durationMinutes": None, "quadrant": None, "state": state, "added": None,
         "completedAt": None, "board": board, "notes": [], "links": [], "subtasks": [],
         "hash": block_hash(blk)}
    for tok in tokens:
        if tok.startswith("#"):
            t["quadrant"] = tok
        elif tok.startswith("(due "):
            t["due"] = tok[5:-1]
        elif tok.startswith("(dur "):
            t["durationMinutes"] = int(re.sub(r"\D", "", tok[5:-1]) or 0)
        elif tok.startswith("(added "):
            t["added"] = tok[7:-1].split()[0]
        elif tok.startswith("(done "):
            t["completedAt"] = done_iso(tok)
    for raw in blk[1:]:
        s = body(raw)[2:]
        m = re.match(r"^- \[([ x])\] (.*)$", s)
        if m:
            t["subtasks"].append({"text": m.group(2), "done": m.group(1) == "x"})
        elif s.startswith("link: "):
            t["links"].append(s[6:])
        elif s.startswith("note: "):
            t["notes"].append(s[6:])
        else:
            t["description"].append(s[1:] if s.startswith("\\- [") else s)
    return t


def tasks(path, board=None):
    if not os.path.exists(path):
        return []
    lines = read_lines(path)
    return [parse_block(lines[a:b], board) for a, b in blocks(lines)]


def find(lines, tid=None, title=None):
    for a, b in blocks(lines):
        _, ttl, _, i = split_line(lines[a])
        if (tid and i == tid) or (title is not None and unescape(ttl) == title):
            return a, b
    return None


def render_child(kind, v):
    if kind == "subtasks":
        return "  - [%s] %s" % ("x" if v.get("done") else " ", v.get("text", ""))
    if kind == "links":
        return "  link: " + v
    if kind == "notes":
        return "  note: " + v
    return "  " + ("\\" + v if v.startswith("- [") else v)


def child_kind(s):
    s = s[2:]
    if re.match(r"^- \[[ x]\] ", s):
        return "subtasks"
    if s.startswith("link: "):
        return "links"
    if s.startswith("note: "):
        return "notes"
    return "description"


def apply_fields(blk, fields, eol="\n"):
    """Return the new block after setting the given I5 fields. A present key
    replaces the value, null or empty clears it, an absent key keeps it."""
    state, title, tokens, tid = split_line(blk[0])
    old = parse_block(blk)
    # The KB write command writes version 1 (ARCHITECTURE 5.3, O3): a version 0
    # token "(added D via S)" becomes "(added D)" and the source stays as the
    # extra token "(via S)" right behind it.
    v1 = []
    for t in tokens:
        m = re.match(r"^\(added (\d{4}-\d{2}-\d{2}) via ([^()]+)\)$", t)
        if m:
            v1 += ["(added %s)" % m.group(1), "(via %s)" % m.group(2)]
        else:
            v1.append(t)
    tokens = v1

    def put(prefix, value):
        nonlocal tokens
        idx = [i for i, t in enumerate(tokens) if t.startswith(prefix)]
        if value is None:
            tokens = [t for i, t in enumerate(tokens) if i not in idx]
        elif idx:
            tokens[idx[-1]] = value
        elif prefix == "#":
            tokens.insert(0, value)
        else:
            tokens.append(value)

    if fields.get("title"):
        title = escape_title(fields["title"])
    if fields.get("state"):
        state = fields["state"].replace("-", "_")
        if state != "done":
            put("(done ", None)
    if "quadrant" in fields:
        q = fields["quadrant"]
        if q in (None, "", "none"):
            put("#", None)
        else:
            put("#", q if q.startswith("#") else "#" + q)
    if "due" in fields and fields["due"] != old["due"]:
        put("(due ", "(due %s)" % fields["due"] if fields["due"] else None)
    if "durationMinutes" in fields and fields["durationMinutes"] != old["durationMinutes"]:
        v = fields["durationMinutes"]
        put("(dur ", "(dur %dm)" % v if v else None)
    if fields.get("added") and not old["added"]:
        put("(added ", "(added %s)" % fields["added"])
    if state == "done" and fields.get("completedAt"):
        d = dt.datetime.fromisoformat(fields["completedAt"].replace("Z", "+00:00"))
        put("(done ", "(done %s)" % d.isoformat(timespec="minutes"))

    children = [body(l) for l in blk[1:]]
    for kind in ("description", "subtasks", "links", "notes"):
        if kind not in fields:
            continue
        new = fields[kind] or []
        if new == old[kind]:
            continue
        pos = [i for i, c in enumerate(children) if child_kind(c) == kind]
        for n, i in enumerate(pos):
            children[i] = render_child(kind, new[n]) if n < len(new) else None
        extra = [render_child(kind, v) for v in new[len(pos):]]
        at = pos[-1] + 1 if pos else len(children)
        children[at:at] = extra
        children = [c for c in children if c is not None]
    children = [c for c in children if c is not None]
    line = "- [%s] %s" % (MARKS[state], " ".join([title] + tokens))
    if tid:
        line += " <!-- id:%s -->" % tid
    out = [line + eol] + [c + eol for c in children]
    if not blk[-1].endswith("\n"):
        out[-1] = body(out[-1])
    return out


def write_atomic(path, lines):
    tmp = path + ".standin-tmp"
    with open(tmp, "wb") as f:
        f.write("".join(lines).encode())
    os.replace(tmp, path)


def append_block(path, blk, heading=None):
    lines = read_lines(path) if os.path.exists(path) else []
    if lines and not lines[-1].endswith("\n"):
        lines[-1] += "\n"
    if heading and heading + "\n" not in lines:
        lines.append(heading + "\n")
    lines += [body(l) + "\n" for l in blk]
    write_atomic(path, lines)
