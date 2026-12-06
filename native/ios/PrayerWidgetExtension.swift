import WidgetKit
import SwiftUI

struct PrayerWidgetSnapshot: Codable {
    let cityName: String
    let dateLabel: String
    let nextPrayerLabel: String
    let nextPrayerTime: String
    let summaryRow: String
}

struct PrayerEntry: TimelineEntry {
    let date: Date
    let snapshot: PrayerWidgetSnapshot
}

struct PrayerTimelineProvider: TimelineProvider {
    static let appGroupSuite = "group.dev.ezan.vakitrehberi"

    func placeholder(in context: Context) -> PrayerEntry {
        PrayerEntry(
            date: Date(),
            snapshot: PrayerWidgetSnapshot(
                cityName: "İstanbul",
                dateLabel: "07 Ara",
                nextPrayerLabel: "İkindi",
                nextPrayerTime: "15:22",
                summaryRow: "İmsak 06:37 • Akşam 17:43"
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let entry = loadEntry()
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func loadEntry() -> PrayerEntry {
        guard let defaults = UserDefaults(suiteName: Self.appGroupSuite),
              let raw = defaults.string(forKey: "widget_snapshot_json"),
              let data = raw.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(PrayerWidgetSnapshot.self, from: data) else {
            return placeholder(in: Context())
        }
        return PrayerEntry(date: Date(), snapshot: decoded)
    }
}

struct PrayerWidgetEntryView: View {
    var entry: PrayerTimelineProvider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.snapshot.cityName)
                    .font(.caption.bold())
                Spacer()
                Text(entry.snapshot.dateLabel)
                    .font(.caption2)
            }
            Text("\(entry.snapshot.nextPrayerLabel) • \(entry.snapshot.nextPrayerTime)")
                .font(.headline.bold())
            Text(entry.snapshot.summaryRow)
                .font(.caption2)
                .lineLimit(2)
        }
        .padding()
    }
}

struct VakitRehberiWidget: Widget {
    let kind: String = "VakitRehberiWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PrayerTimelineProvider()) { entry in
            PrayerWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Vakit Rehberi")
        .description("Sonraki namaz vakti ve günlük vakit özeti.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
