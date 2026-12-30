"""Which @ui criteria are @manual and why. Read by the COVERAGE table; the tags in the feature files match it."""
R = {
    "pixels": "needs to know which picture is drawn; the tree names every photo the same and the suite's VM has no screen recording permission",
    "wikimedia": "E7 gives no way to fake the Wikimedia picture with photo access refused, or an image URL on another host",
    "handoff": "E8 records what the app would do; it cannot refuse the paste, put another app in front or hold Barry's own copied text, and names no record for a clear or a deletion",
    "perf": "a timing or idle-cost percentile; manual in v2 (E12)",
    "seam": "needs a record or stand-in that no decision names (file writes or reads of the app, focus stand-in for the app)",
    "defaultcalendar": "E9 has no field that marks the default calendar of macOS",
    "folder": "needs the folder backend (phase 3)",
    "look": "colour, theme, motion, text size, grayscale or screenshots; the tree cannot show it",
    "voiceover": "a spoken announcement cannot be observed through the tree",
    "code": "a scan of the build's source; the suite is black box",
    "system": "needs the hotkey recorder (manual by E13), another program holding the hotkey, or changes the login items",
    "owner": "manual by FD5",
}
MANUAL = {
    "pixels": "US-02/5,6,7,17",
    "wikimedia": "US-02/9,16",
    "handoff": "US-10/6,7,8,10,13",
    "perf": "US-04/8 US-11/4 US-21/2,3,7,8",
    "seam": "US-08/12 US-37/11 US-44/12",
    "defaultcalendar": "US-37/6",
    "folder": "US-14/7 US-19/10,21 US-49/7,12,13,14",
    "look": "US-20/1,2,3,4,5,6,10,14",
    "voiceover": "US-20/8,12",
    "code": "US-20/13",
    "system": "US-19/2 US-21/5 US-26/15",
    "owner": "US-20/9",
}


def by_tag():
    out = {}
    for reason, text in MANUAL.items():
        for part in text.split():
            us, nums = part.split("/")
            for n in nums.split(","):
                if n.isdigit():
                    out["AC_%s_AC%s" % (us, n)] = reason
    return out
