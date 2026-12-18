import WidgetKit
import SwiftUI

struct ClockEntry: TimelineEntry {
    let date: Date
    let config: WidgetStyleConfig
}

struct ClockProvider: TimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: Date(), config: WidgetConfigStore.load())
    }

    func getSnapshot(in context: Context, completion: @escaping (ClockEntry) -> Void) {
        completion(ClockEntry(date: Date(), config: WidgetConfigStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ClockEntry>) -> Void) {
        let config = WidgetConfigStore.load()
        let now = Date()
        var entries: [ClockEntry] = []
        for minuteOffset in stride(from: 0, to: 60, by: 5) {
            if let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: now) {
                entries.append(ClockEntry(date: entryDate, config: config))
            }
        }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(3600))))
    }
}

struct ShosFruitsClockWidgetView: View {
    var entry: ClockProvider.Entry

    var body: some View {
        WidgetClockPreview(config: entry.config)
    }
}

struct ShosFruitsClockWidget: Widget {
    let kind: String = "ShosFruitsClockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ClockProvider()) { entry in
            ShosFruitsClockWidgetView(entry: entry)
        }
        .configurationDisplayName("ShosFruits Clock")
        .description("Часы и дата в стиле Black / White Liquid Glass.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
