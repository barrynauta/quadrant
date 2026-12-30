import AppKit
import SwiftUI
import QuadrantCore

/// The design tokens of `specs/ux/macos/tokens.json` (NAT-19). The only file of the UI with literal
/// colours, type styles, sizes, spacing and icon names; views use these names.
enum Token {
    enum color {
        static let accent = Color.accentColor
        static let background = Color(nsColor: .windowBackgroundColor)
        static let surface = Color(nsColor: .controlBackgroundColor)
        static let surfaceSunken = Color(nsColor: .quaternarySystemFill)
        static let textPrimary = Color(nsColor: .labelColor)
        static let textSecondary = Color(nsColor: .secondaryLabelColor)
        static let textTertiary = Color(nsColor: .tertiaryLabelColor)
        static let separator = Color(nsColor: .separatorColor)
        static let overdue = Color(nsColor: .systemRed)
        static let overlap = Color(nsColor: .systemOrange)
        static let inProgress = Color(nsColor: .systemBlue)
        static let armUnarmed = Color(nsColor: .secondaryLabelColor)
        static let armArmed = Color(nsColor: .systemRed)
        static let armRunning = Color(nsColor: .systemGreen)
        static let armWaiting = Color(nsColor: .systemYellow)
        static let armMissed = Color(nsColor: .systemGray)
        static let noticeError = Color(nsColor: .systemRed)
        static let noticeWarning = Color(nsColor: .systemOrange)
        static let noticeInfo = Color(nsColor: .systemBlue)
        static let noticeBackground = Color(nsColor: .controlBackgroundColor)
        static let nowLine = Color(nsColor: .systemRed)
        static let event = Block(edge: Color(nsColor: .systemPurple))
        static let taskBlock = Block(edge: .accentColor)
        static let quickBlock = Block(edge: Color(nsColor: .systemGray))
    }

    /// CR-04 (Barry, 22 Dec 2026, "it doesn't look attractive"): every quadrant has its own colour, as in Focus Board.
    enum quadrant {
        // Barry, 23 Dec 2026: the colours of the Focus Board: red urgent, purple important, rose follow-up, blue later, grey unsorted
        static let palette: [Color] = [Color(red: 0.93, green: 0.30, blue: 0.28), Color(red: 0.80, green: 0.36, blue: 0.95), Color(red: 0.93, green: 0.30, blue: 0.40),
                                       Color(red: 0.25, green: 0.56, blue: 1.0), Color(nsColor: .systemTeal), Color(nsColor: .systemGreen)]
        static let unsorted = Color(white: 0.55)
        static let known: [String: Int] = ["#urgent": 0, "#important": 1, "#followup": 2, "#low": 3]
        static let subtitle: [String: String] = ["#urgent": "#urgent", "#important": "#important", "#followup": "#followup", "#low": "#low"]
        /// Text on a solid quadrant band: dark on the light colours (yellow, green), white on the rest.
        static func ink(_ key: String?) -> Color { ["#followup", "#low"].contains(key ?? "") ? Color.black : Color.white }
        static func tint(_ key: String?, in quadrants: [Quadrant]) -> Color? {
            guard let key else { return nil }
            if let i = known[key] { return palette[i] }
            guard let i = quadrants.firstIndex(where: { $0.key == key }) else { return nil }
            return palette[i % palette.count]
        }
    }

    /// A day block: an edge colour and the same colour as a light fill (15 % in light, 25 % in dark).
    struct Block {
        let edge: Color
        func fill(_ scheme: ColorScheme) -> Color { edge.opacity(scheme == .dark ? 0.25 : 0.15) }
    }

    enum material {
        static func overPhoto(solid: Bool) -> AnyShapeStyle {
            solid ? AnyShapeStyle(color.surface) : AnyShapeStyle(.regularMaterial)
        }
    }

    enum type {
        static let largeTitle = Font.title2
        static let title = Font.title3
        static let headline = Font.headline
        static let body = Font.body
        static let callout = Font.callout
        static let caption = Font.caption
        static let caption2 = Font.caption2
        static let timer = Font.title2.monospacedDigit()
        static var menubar: NSFont { NSFont.monospacedDigitSystemFont(ofSize: NSFont.menuBarFont(ofSize: 0).pointSize, weight: .regular) }
    }

    enum space {
        static let none: CGFloat = 0
        static let xs: CGFloat = 2
        static let s: CGFloat = 4
        static let m: CGFloat = 8
        static let l: CGFloat = 12
        static let xl: CGFloat = 16
        static let xxl: CGFloat = 24
    }

    enum radius {
        static let card: CGFloat = 8
        static let row: CGFloat = 6
        static let chip: CGFloat = 4
        static let panel: CGFloat = 12
    }

    enum size {
        // CR-03 and CR-07 (Barry, 23 Dec 2026, "too little, make it taller"): wide enough for a 2x2 matrix, as tall as the
        // screen allows up to 1000 pt (at least 640), so each quadrant shows about five tasks
        static var popover: CGSize {
            let free = (NSScreen.main?.visibleFrame.height ?? 800) - 80
            return CGSize(width: 680, height: min(1000, max(640, free)))
        }
        static let windowMin = CGSize(width: 640, height: 480)
        static let windowDefault = CGSize(width: 900, height: 640)
        static let captureWidth: CGFloat = 520
        static let photoPopover: CGFloat = 150
        static let photoWindow: CGFloat = 200
        static let photoNone: CGFloat = 56
        /// No photo but a weather card: room for the card with its "as of" line (23 Dec 2026).
        static let weatherBand: CGFloat = 136
        static let windowSplit: CGFloat = 900
        static let hour: CGFloat = 48
        static let blockMin: CGFloat = 22
        static let control: CGFloat = 22
        static let hairline: CGFloat = 1
        static let edge: CGFloat = 3
        static let hourLabel: CGFloat = 48
        static let resizeEdge: CGFloat = 6
        static let settings = CGSize(width: 560, height: 460)
        static let field: CGFloat = 200
        static let numberField: CGFloat = 64
        static let editorWidth: CGFloat = 260
        static let descriptionMin: CGFloat = 80
        static let itemPane: CGFloat = 360
        static let tomato: CGFloat = 15
        static let menubarIcon: CGFloat = 16
    }

    enum motion {
        static func move(reduced: Bool) -> Animation? { reduced ? nil : .easeInOut(duration: 0.2) }
        static func notice(reduced: Bool) -> Animation? { reduced ? nil : .easeInOut(duration: 0.15) }
    }

    enum icon {
        static let menubar = "square.grid.2x2"
        static let bell = "bell" // CR-13
        static let bellOn = "bell.fill"
        static let waiting = "tray.full" // CR-18
        static let menubarTimer = "timer"
        static let refresh = "arrow.clockwise"
        static let more = "ellipsis.circle"
        static let open = "circle"
        static let inProgress = "circle.lefthalf.filled"
        static let done = "checkmark.circle.fill"
        static let saving = "arrow.triangle.2.circlepath"
        static let unsaved = "pencil.circle"
        static let overdue = "exclamationmark.circle.fill"
        static let overlap = "square.on.square"
        static let onDay = "calendar.badge.clock"
        static let hidden = "eye.slash"
        static let shown = "eye"
        static let remove = "minus.circle"
        static let stop = "stop.fill"
        static let pomodoro = "timer"
        static let noticeError = "xmark.octagon.fill"
        static let noticeWarning = "exclamationmark.triangle.fill"
        static let noticeInfo = "info.circle.fill"
        static let dismiss = "xmark"
        static let downloading = "icloud.and.arrow.down"
        static let offline = "icloud.slash"
        static let back = "chevron.left"
        static let forward = "chevron.right"
        static let claude = "terminal"
        static let sendToDay = "calendar.badge.plus"
        static let addQuick = "plus"
        static let restore = "arrow.uturn.backward"
        static let window = "macwindow"
        static let check = "checkmark"
        static let unfolded = "chevron.down"
        static let general = "gearshape"
        static let boards = "tray.2"
        static let home = "house"
        static let capture = "keyboard"

        /// `icon.weather`: the symbol of a WMO weather code.
        /// The weather card's filled symbols (design sheet, 23 Dec 2026).
        enum weatherCard {
            static let sunny = "sun.max.fill", partly = "cloud.sun.fill", cloudy = "cloud.fill", fog = "cloud.fog.fill"
            static let drizzle = "cloud.drizzle.fill", rain = "cloud.rain.fill", snow = "cloud.snow.fill", storm = "cloud.bolt.fill"
        }
        static func weather(_ code: Int) -> String {
            switch code {
            case 0: return "sun.max"
            case 1, 2: return "cloud.sun"
            case 45, 48: return "cloud.fog"
            case 51...67, 80...82: return "cloud.rain"
            case 71...77, 85, 86: return "cloud.snow"
            case 95...99: return "cloud.bolt"
            default: return "cloud"
            }
        }
    }
}

/// `icon.arm.*`: the custom symbol `quadrant.tomato` (U1), drawn as a shape so it needs no asset
/// catalogue: outline or filled, with the slash or the badge of each arm state.
struct TomatoIcon: View {
    enum Badge { case none, ellipsis, hourglass, play, checkmark, slash }
    let filled: Bool
    let badge: Badge
    let tint: Color
    @ScaledMetric(relativeTo: .caption) private var side = Token.size.tomato

    private struct Fruit: Shape {
        func path(in r: CGRect) -> Path {
            Path(ellipseIn: CGRect(x: r.minX + r.width * 0.06, y: r.minY + r.height * 0.24, width: r.width * 0.88, height: r.height * 0.70))
        }
    }

    private struct Leaf: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.34))
            p.addLine(to: CGPoint(x: r.minX + r.width * 0.26, y: r.minY + r.height * 0.16))
            p.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.34))
            p.addLine(to: CGPoint(x: r.maxX - r.width * 0.26, y: r.minY + r.height * 0.16))
            p.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.34))
            p.addLine(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.04))
            return p
        }
    }

    private struct Slash: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.minY + r.height * 0.12))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            return p
        }
    }

    private var badgeName: String? {
        switch badge {
        case .ellipsis: return "ellipsis.circle.fill"
        case .hourglass: return "hourglass.circle.fill"
        case .play: return "play.circle.fill"
        case .checkmark: return "checkmark.circle.fill"
        case .none, .slash: return nil
        }
    }

    var body: some View {
        ZStack {
            if filled { Fruit().fill(tint) } else { Fruit().stroke(tint, lineWidth: 1.3) }
            Leaf().stroke(filled ? Color(nsColor: .systemGreen) : tint, style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
            if badge == .slash { Slash().stroke(tint, style: StrokeStyle(lineWidth: 1.5, lineCap: .round)) }
        }
        .frame(width: side, height: side)
        .overlay(alignment: .bottomTrailing) {
            if let badgeName {
                Image(systemName: badgeName).resizable().frame(width: side * 0.6, height: side * 0.6)
                    .foregroundStyle(Token.color.textPrimary, Token.color.background)
                    .offset(x: side * 0.25, y: side * 0.15)
            }
        }
    }
}
