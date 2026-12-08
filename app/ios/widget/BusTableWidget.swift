import AppIntents
import SwiftUI
import WidgetKit

// A home screen widget with the next departures of one saved stop.

struct StopEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Stop"
    static var defaultQuery = StopQuery()

    // "<driver id>/<stop id>"; driver ids contain no "/".
    let id: String
    let name: String
    let detail: String

    init(_ stop: SavedStop) {
        id = stop.key
        name = stop.name
        detail = ([stop.city] + (stop.lines.isEmpty ? [] : [stop.lines.joined(separator: ", ")]))
            .joined(separator: " · ")
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(detail)")
    }
}

struct StopQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [StopEntity] {
        Shared.stops().filter { identifiers.contains($0.key) }.map(StopEntity.init)
    }

    func suggestedEntities() async throws -> [StopEntity] {
        Shared.stops().map(StopEntity.init)
    }

    func defaultResult() async -> StopEntity? {
        Shared.stops().first.map(StopEntity.init)
    }
}

// The lines of the chosen stop: those of its filter, and those departing now.
struct LineOptions: DynamicOptionsProvider {
    @IntentParameterDependency<SelectStop>(\.$stop)
    var selection

    func results() async throws -> [String] {
        let chosen: StopEntity? = selection?.stop
        guard let stop = Shared.stops().first(where: { $0.key == chosen?.id }) else { return [] }
        let answer = await Engine.load(stop, settings: Shared.account(stop.provider), now: Date())
        return stop.lines + answer.lines.filter { !stop.lines.contains($0) }
    }
}

struct SelectStop: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Stop"
    static var description = IntentDescription("Choose one of your saved stops.")

    @Parameter(title: "Stop")
    var stop: StopEntity?

    // None: the lines the app shows for the stop.
    @Parameter(title: "Lines", optionsProvider: LineOptions())
    var lines: [String]?
}

struct Board: TimelineEntry {
    var date: Date
    var title = "Departures"
    var departures: [Departure] = []
    var message = ""
    var attribution = ""
    var updated: Date?
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> Board {
        Board(date: Date())
    }

    func snapshot(for configuration: SelectStop, in context: Context) async -> Board {
        await board(for: configuration)
    }

    func timeline(for configuration: SelectStop, in context: Context) async -> Timeline<Board> {
        let first = await board(for: configuration)
        // One more picture for every departure that leaves, so that the widget
        // stays right until iOS lets it load again.
        var entries = [first]
        for departure in first.departures.prefix(10) {
            let left = departure.date.addingTimeInterval(60)
            if left > entries[entries.count - 1].date {
                var later = first
                later.date = left
                later.departures = first.departures.filter { $0.date.addingTimeInterval(60) > left }
                entries.append(later)
            }
        }
        return Timeline(entries: entries, policy: .after(first.date.addingTimeInterval(10 * 60)))
    }

    private func board(for configuration: SelectStop) async -> Board {
        let now = Date()
        let stops = Shared.stops()
        // The stop as the app has it now: its line filter may have changed.
        guard let stop = stops.first(where: { $0.key == configuration.stop?.id }) else {
            let message = stops.isEmpty
                ? "Add a stop in Bus Table first."
                : "Edit the widget to choose a stop."
            return Board(date: now, message: message)
        }
        let lines = configuration.lines.flatMap { $0.isEmpty ? nil : $0 }
        let result = await Engine.load(stop, settings: Shared.account(stop.provider), lines: lines, now: now)
        let message = !result.error.isEmpty
            ? result.error
            : (result.departures.isEmpty ? "No upcoming departures" : "")
        return Board(date: now, title: stop.name, departures: result.departures, message: message,
                     attribution: result.attribution, updated: result.error.isEmpty ? now : nil)
    }
}

struct BoardView: View {
    @Environment(\.widgetFamily) private var family
    let board: Board

    private var rows: Int {
        switch family {
        case .systemLarge: return 10
        default: return 4
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(board.title).font(.headline).lineLimit(1)
            if !board.message.isEmpty {
                Text(board.message).font(.caption).foregroundStyle(.secondary).lineLimit(3)
            }
            ForEach(Array(board.departures.prefix(rows).enumerated()), id: \.offset) { _, departure in
                Row(departure: departure, wide: family != .systemSmall)
            }
            Spacer(minLength: 0)
            footer.font(.system(size: 8)).foregroundStyle(.secondary).lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(.background, for: .widget)
    }

    // The attribution is required by the data licences.
    private var footer: Text {
        guard let updated = board.updated else { return Text(board.attribution) }
        return Text("\(board.attribution) · updated \(updated.formatted(date: .omitted, time: .shortened))")
    }
}

struct Row: View {
    let departure: Departure
    let wide: Bool

    var body: some View {
        HStack(spacing: 6) {
            Text(departure.line)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: 34, height: 17)
                .background(Color(hex: departure.color), in: RoundedRectangle(cornerRadius: 4))
            if wide {
                Text(departure.direction).font(.caption).lineLimit(1).strikethrough(departure.cancelled)
            }
            Spacer(minLength: 0)
            // "~": only the timetable is known.
            Text((departure.realtime ? "" : "~") + departure.date.formatted(date: .omitted, time: .shortened))
                .font(.caption.monospacedDigit())
                .strikethrough(departure.cancelled)
                .foregroundStyle(departure.cancelled || departure.delayMinutes > 2 ? Color.red : Color.primary)
        }
    }
}

extension Color {
    // "#rrggbb", as core/transit.js gives it.
    init(hex: String) {
        let value = UInt32(hex.dropFirst(), radix: 16) ?? 0x95276e
        self.init(red: Double((value >> 16) & 0xff) / 255,
                  green: Double((value >> 8) & 0xff) / 255,
                  blue: Double(value & 0xff) / 255)
    }
}

@main
struct BusTableWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "stop", intent: SelectStop.self, provider: Provider()) { board in
            BoardView(board: board)
        }
        .configurationDisplayName("Departures")
        .description("Next departures of one of your stops.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
