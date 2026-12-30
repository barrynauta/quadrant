import QuadrantCore
import SwiftUI

/// V1 Home: the photo band with weather and Pomodoro, then the home tasks of the shown boards.
struct HomePage: View {
    let model: AppModel
    let inWindow: Bool

    var body: some View {
        let home = MatrixView.homeList(boards: model.shownBoards.map { model.tasks(of: $0.id) }, quadrants: model.settings.quadrants, horizon: model.horizon, today: model.today)
        ScrollView {
            VStack(spacing: Token.space.none) {
                HomeBand(model: model, height: model.photo == nil ? Token.size.photoNone : (inWindow ? Token.size.photoWindow : Token.size.photoPopover))
                VStack(alignment: .leading, spacing: Token.space.m) {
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
                if let weather = model.weather { tile { WeatherTile(model: model, weather: weather) } }
                Spacer(minLength: Token.space.none)
                VStack(alignment: .trailing, spacing: Token.space.s) {
                    if model.photoCredit { tile { Text(TX("home.photo.wikimedia")).font(Token.type.caption2).foregroundStyle(Token.color.textPrimary) } }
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

struct WeatherTile: View {
    let model: AppModel
    let weather: WeatherReport

    var body: some View {
        let values = ["place": weather.place, "temperature": Formats.temperature(weather.temperature), "conditions": weather.conditions,
                      "low": Formats.temperature(weather.low), "high": Formats.temperature(weather.high), "time": model.formats.time(weather.fetchedAt)]
        HStack(spacing: Token.space.m) {
            Image(systemName: Token.icon.weather(weather.code)).font(Token.type.title)
            VStack(alignment: .leading, spacing: Token.space.xs) {
                Text(TX("home.weather.now", values)).font(Token.type.callout)
                Text(TX("home.weather.today", values)).font(Token.type.caption)
                if model.weatherIsOld { Text(TX("home.weather.asOf", values)).font(Token.type.caption) }
            }
        }
        .foregroundStyle(Token.color.textPrimary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TX(model.weatherIsOld ? "home.weather.asOf.aria" : "home.weather.aria", values))
        .accessibilityAddTraits(.isStaticText)
        .accessibilityIdentifier("home.weather")
    }
}
