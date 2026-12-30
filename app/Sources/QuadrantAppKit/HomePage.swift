import QuadrantCore
import SwiftUI

/// V1 Home: the photo band with weather and Pomodoro, then the home tasks of the shown boards.
struct HomePage: View {
    let model: AppModel
    let inWindow: Bool

    var body: some View {
        let home = MatrixView.homeList(boards: model.shownBoards.map { model.tasks(of: $0.id) }, quadrants: model.settings.quadrants, horizon: model.horizon, today: model.today,
                                         dueBy: model.showAllDates ? nil : model.today) // operator patch CR-11
        ScrollView {
            VStack(spacing: Token.space.none) {
                HomeBand(model: model, height: model.photo == nil ? (model.weather == nil ? Token.size.photoNone : Token.size.weatherBand) : (inWindow ? Token.size.photoWindow : Token.size.photoPopover))
                VStack(alignment: .leading, spacing: Token.space.m) {
                    WaitingCard(model: model) // CR-18
                    if model.shownBoards.isEmpty {
                        NoBoardsShown(model: model)
                    } else {
                        TaskList(model: model, tasks: home.tasks)
                        HiddenCountLine(model: model, hidden: home.hidden)
                        if home.tasks.isEmpty, home.hidden == 0 {
                            Text(TX("home.nothingUrgent")).font(Token.type.body).foregroundStyle(Token.color.textSecondary)
                                .frame(maxWidth: .infinity).padding(Token.space.xxl)
                        }
                    }
                }
                .padding(Token.space.xl)
            }
        }
        .accessibilityElement(children: .contain).accessibilityIdentifier("home")
    }
}

struct HomeBand: View {
    let model: AppModel
    let height: CGFloat
    @Environment(\.accessibilityReduceTransparency) private var solid

    var body: some View {
        ZStack(alignment: .bottom) {
            if let photo = model.photo {
                Token.color.surface.overlay { Image(nsImage: photo).resizable().scaledToFill() }.clipped()
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(TX("home.photo.aria"))
                    .accessibilityAddTraits(.isImage)
                    .accessibilityIdentifier("home.photo")
            } else {
                Token.color.surface
            }
            HStack(alignment: .bottom, spacing: Token.space.m) {
                if let weather = model.weather { WeatherTile(model: model, weather: weather) } // its own card (Barry's design sheet, 23 Dec 2026)
                Spacer(minLength: Token.space.none)
                VStack(alignment: .trailing, spacing: Token.space.s) {
                    if model.photoCredit { tile { Text(model.photoCreditText).font(Token.type.caption2).foregroundStyle(Token.color.textPrimary) } }
                    pomodoro
                }
            }
            .padding(.horizontal, Token.space.xl)
            .padding(.vertical, Token.space.m)
        }
        .frame(height: height)
    }

    private var pomodoro: some View {
        Button { model.pomodoro() } label: {
            tile { Label(TX("home.pomodoro"), systemImage: Token.icon.pomodoro).font(Token.type.body).foregroundStyle(Token.color.textPrimary) }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(TX("home.pomodoro.aria", ["focus": String(model.settings.pomodoroFocusMinutes), "break": String(model.settings.pomodoroBreakMinutes)]))
        .accessibilityIdentifier("home.pomodoro")
    }

    private func tile(@ViewBuilder _ content: () -> some View) -> some View {
        content().padding(.horizontal, Token.space.m).padding(.vertical, Token.space.s)
            .background(Token.material.overPhoto(solid: solid), in: RoundedRectangle(cornerRadius: Token.radius.card))
    }
}

/// The weather card: a gradient and a large coloured symbol per kind of weather, white text
/// (Barry's design sheet, 23 Dec 2026). An old report is shown greyed.
struct WeatherTile: View {
    let model: AppModel
    let weather: WeatherReport

    var body: some View {
        let values = ["place": weather.place, "temperature": Formats.temperature(weather.temperature), "conditions": weather.conditions,
                      "low": Formats.temperature(weather.low), "high": Formats.temperature(weather.high), "time": model.formats.time(weather.fetchedAt)]
        let look = WeatherLook(code: weather.code)
        HStack(spacing: Token.space.l) {
            look.icon
                .font(.system(size: 40))
                .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                .frame(width: 52)
            VStack(alignment: .leading, spacing: Token.space.xs) {
                Text(TX("home.weather.now", values)).font(.system(.title3, weight: .bold))
                Text(TX("home.weather.today", values)).font(.system(.callout, weight: .medium)).opacity(0.92)
                if model.weatherIsOld { Text(TX("home.weather.asOf", values)).font(Token.type.caption).opacity(0.92) }
            }
            .shadow(color: .black.opacity(0.18), radius: 1, y: 1)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, Token.space.l)
        .padding(.vertical, Token.space.m)
        .background(LinearGradient(colors: look.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .saturation(model.weatherIsOld ? 0.25 : 1)
        .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TX(model.weatherIsOld ? "home.weather.asOf.aria" : "home.weather.aria", values))
        .accessibilityAddTraits(.isStaticText)
        .accessibilityIdentifier("home.weather")
    }
}

/// Colours and symbol per WMO weather code. The gradients are dark enough for white text (the sunny
/// one ends in a deep orange, so the range stays readable).
struct WeatherLook {
    enum Kind { case sunny, partly, cloudy, fog, drizzle, rain, snow, storm }
    let kind: Kind

    init(code: Int) {
        switch code {
        case 0: kind = .sunny
        case 1, 2: kind = .partly
        case 45, 48: kind = .fog
        case 51...57: kind = .drizzle
        case 61...67, 80...82: kind = .rain
        case 71...77, 85, 86: kind = .snow
        case 95...99: kind = .storm
        default: kind = .cloudy
        }
    }

    private static func c(_ hex: UInt32) -> Color {
        Color(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    var colors: [Color] {
        switch kind {
        case .drizzle: return [Self.c(0x56707F), Self.c(0x2F4552)]
        case .snow: return [Self.c(0x6A90B3), Self.c(0x355475)]
        case .rain: return [Self.c(0x2B4C86), Self.c(0x172A55)]
        case .sunny: return [Self.c(0xE8800E), Self.c(0x962C08)]
        case .fog: return [Self.c(0x587069), Self.c(0x2F403D)]
        case .cloudy: return [Self.c(0x6E8798), Self.c(0x3C5466)]
        case .partly: return [Self.c(0x3A97D4), Self.c(0x1C5C93)]
        case .storm: return [Self.c(0x45306F), Self.c(0x1B1538)]
        }
    }

    private static let cloud = Color(white: 0.96)
    private static let drop = c(0x8ECBF0)
    private static let sun = c(0xFFC93C)

    @ViewBuilder var icon: some View {
        switch kind {
        case .sunny: Image(systemName: Token.icon.weatherCard.sunny).symbolRenderingMode(.palette).foregroundStyle(Self.c(0xFFE066), Self.sun)
        case .partly: Image(systemName: Token.icon.weatherCard.partly).symbolRenderingMode(.palette).foregroundStyle(Self.cloud, Self.sun)
        case .cloudy: Image(systemName: Token.icon.weatherCard.cloudy).symbolRenderingMode(.palette).foregroundStyle(Self.cloud)
        case .fog: Image(systemName: Token.icon.weatherCard.fog).symbolRenderingMode(.palette).foregroundStyle(Self.cloud, Color(white: 0.8))
        case .drizzle: Image(systemName: Token.icon.weatherCard.drizzle).symbolRenderingMode(.palette).foregroundStyle(Self.cloud, Self.drop)
        case .rain: Image(systemName: Token.icon.weatherCard.rain).symbolRenderingMode(.palette).foregroundStyle(Color(white: 0.82), Self.drop)
        case .snow: Image(systemName: Token.icon.weatherCard.snow).symbolRenderingMode(.palette).foregroundStyle(Self.cloud, .white)
        case .storm: Image(systemName: Token.icon.weatherCard.storm).symbolRenderingMode(.palette).foregroundStyle(Color(white: 0.72), Self.sun)
        }
    }
}
