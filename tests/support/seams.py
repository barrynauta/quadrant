"""The test seams of decisions E6 to E13 (test builds only). The suite writes the
files the app reads and reads the records the app writes. Field names that no
decision gives are never assumed: a record is searched by its values."""
import datetime as dt
import json
import struct
import zlib

NOTIFY = "be.nauta.quadrant.test."


def defaults(w):
    """Set for every @ui app process: a clock file, and the records that keep the
    app away from Warp, the pasteboard and the network."""
    clock = w.root / "clock.json"
    clock.write_text("{}")
    for name, path in (("QUADRANT_CLOCK_FILE", clock),
                       ("QUADRANT_NOTIFICATION_LOG", w.root / "notifications.jsonl"),
                       ("QUADRANT_HANDOFF_RECORD", w.root / "handoff.jsonl"),
                       ("QUADRANT_NETWORK_LOG", w.root / "network.jsonl")):
        w.extra_env.setdefault(name, str(path))


def lines(w, name):
    p = w.root / name
    if not p.exists():
        return []
    out = []
    for text in p.read_text(errors="replace").split("\n"):
        if text.strip():
            try:
                out.append(json.loads(text))
            except ValueError:
                pass  # a line the app is still writing
    return out


def notifications(w):
    return lines(w, "notifications.jsonl")


def network(w, part=""):
    return [r for r in lines(w, "network.jsonl") if part in str(r.get("url", ""))]


def handoff(w, step=None):
    return [r for r in lines(w, "handoff.jsonl") if step is None or r.get("step") == step]


def values(record):
    """Every string of a record, apart from its time and step name (E8 names no content fields)."""
    out = []

    def walk(node):
        if isinstance(node, dict):
            for k, v in node.items():
                if k not in ("time", "step"):
                    walk(v)
        elif isinstance(node, list):
            for v in node:
                walk(v)
        elif isinstance(node, str):
            out.append(node)
    walk(record)
    return out


def content(record):
    """The longest string of a record: the text, the configuration or the URL it would use."""
    return max(values(record), key=len, default="")


def when(record):
    return dt.datetime.fromisoformat(str(record["time"]).replace("Z", "+00:00"))


# ---------- fixtures ----------
def weather_body(temperature=7.3, low=3.2, high=12.4, date="2026-12-21"):
    """An Open-Meteo forecast answer as the service sends it."""
    return json.dumps({
        "latitude": 50.8, "longitude": 4.4, "generationtime_ms": 0.05, "utc_offset_seconds": 3600,
        "timezone": "Europe/Brussels", "timezone_abbreviation": "CET", "elevation": 28.0,
        "current_units": {"time": "iso8601", "interval": "seconds", "temperature_2m": "°C", "weather_code": "wmo code",
                          "weathercode": "wmo code", "is_day": "", "apparent_temperature": "°C",
                          "relative_humidity_2m": "%", "precipitation": "mm", "wind_speed_10m": "km/h"},
        "current": {"time": date + "T10:00", "interval": 900, "temperature_2m": temperature, "weather_code": 3,
                    "weathercode": 3, "is_day": 1, "apparent_temperature": temperature, "relative_humidity_2m": 80,
                    "precipitation": 0.0, "wind_speed_10m": 10.0},
        "daily_units": {"time": "iso8601", "weather_code": "wmo code", "weathercode": "wmo code",
                        "temperature_2m_max": "°C", "temperature_2m_min": "°C"},
        "daily": {"time": [date], "weather_code": [61], "weathercode": [61], "temperature_2m_max": [high],
                  "temperature_2m_min": [low], "precipitation_sum": [0.4],
                  "precipitation_probability_max": [40]},
    })


COLOURS = {"red": (220, 30, 30), "green": (30, 190, 30), "blue": (30, 30, 220), "yellow": (230, 220, 20)}


def png(path, colour, width=1200, height=800):
    """A solid colour image: a real picture without any personal content."""
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    row = b"\0" + bytes(COLOURS[colour]) * width
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
                     + chunk(b"IDAT", zlib.compress(row * height)) + chunk(b"IEND", b""))


def sidecar(image, title):
    image.with_suffix(".json").write_text(json.dumps({
        "title": title, "author": "Test Author", "licence": "CC0",
        "source URL": "https://commons.wikimedia.org/wiki/File:" + title,
        "sourceURL": "https://commons.wikimedia.org/wiki/File:" + title}))


def album(folder, name, colour="red"):
    """An album (E13: a subfolder of the photo fixture) with one solid image."""
    d = folder / name
    d.mkdir(parents=True, exist_ok=True)
    png(d / "1.png", colour)


def calendar_text(names, events):
    """The calendar fixture of E9. events: (calendar name, title, start hm, end hm)."""
    ids = {n: "cal-" + n.lower() for n in names}
    return json.dumps({
        "calendars": [{"id": ids[n], "name": n, "colour": "#3366CC"} for n in names],
        "events": [{"calendar": ids.get(c, "cal-" + c.lower()), "title": t, "start": "2026-12-21T%s:00+01:00" % s,
                    "end": "2026-12-21T%s:00+01:00" % e, "allDay": False} for c, t, s, e in events]})
