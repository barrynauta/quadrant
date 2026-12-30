"""Which @ui criteria are @manual and why. Read by the COVERAGE table; the tags in the feature files match it."""
R = {
    "clock": "needs time to pass, sleep and wake, or a time zone change in a running app; no seam moves a running clock",
    "weather": "needs a weather, photo or network seam whose fixture format and request record no decision names",
    "handoff": "the Warp, marker, pasteboard and paste seams have no names; without them a press drives the real Warp",
    "perf": "a timing or idle-cost percentile; reading through accessibility distorts it and no signpost names are given",
    "watch": "needs the watch seam off or failing; no decision names how",
    "calendar": "needs calendar names and a selection in the fixture, or an event added later; no format is given",
    "notification": "a system notification cannot be read through the app's accessibility tree; no record seam is named",
    "drag": "drag onto a time of day: the grid shows no readable hour labels, so a drop point would come from this build",
    "folder": "needs the folder backend (phase 3)",
    "look": "colour, theme, motion, text size, grayscale or screenshots; the tree cannot show it",
    "voiceover": "a spoken announcement cannot be observed through the tree",
    "code": "a scan of the build's source; the suite is black box",
    "seam": "needs a seam no decision names (focus stand-in for the app, file access record, slow board load, app's own file writes)",
    "system": "would change this Mac (login item) or needs another program holding a global hotkey",
    "picker": "needs a fixture for places or albums (no format named), or a hotkey recorder interaction no decision describes",
    "firstrun": "needs a 30 to 60 s real wait (limit of E3) or a photo or calendar fixture with names",
    "owner": "manual by FD5",
}
MANUAL = {
    "clock": "US-01/9,10 US-11/11 US-13/9 US-17/6,7,17,21,23 US-18/9",
    "weather": "US-01/5 US-02/1,2,3,5,6,7,9,10,11,13,14,15,16,17",
    "handoff": "US-10/1,2,3,4,5,6,7,8,10,11,12,13,15",
    "perf": "US-04/8 US-11/4 US-21/2,3,7,8",
    "watch": "US-11/2,3,7",
    "calendar": "US-12/1,2,4,6,7",
    "notification": "US-03/5 US-17/13,19 US-49/10",
    "drag": "US-13/3",
    "folder": "US-14/7 US-19/10,21 US-49/7,12,13,14",
    "look": "US-20/1,2,3,4,5,6,10,14",
    "voiceover": "US-20/8,12",
    "code": "US-20/13",
    "seam": "US-08/12 US-21/6 US-37/11 US-44/12",
    "system": "US-19/2 US-21/5 US-26/15",
    "picker": "US-19/3,4",
    "firstrun": "US-37/6,8,10,12,16",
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
