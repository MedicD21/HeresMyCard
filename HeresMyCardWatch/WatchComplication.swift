import WidgetKit
import SwiftUI

// MARK: - WatchComplication
// ClockKit-style complication using WidgetKit (watchOS 9+).
// Shows a quick-launch button that opens the Watch app directly.

struct WatchComplicationProvider: TimelineProvider {
    func placeholder(in context: Context) -> WatchComplicationEntry {
        WatchComplicationEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (WatchComplicationEntry) -> Void) {
        completion(WatchComplicationEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WatchComplicationEntry>) -> Void) {
        let entry = WatchComplicationEntry(date: Date())
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

struct WatchComplicationEntry: TimelineEntry {
    let date: Date
}

// MARK: - Complication Views

struct WatchComplicationCornerView: View {
    var body: some View {
        ZStack {
            Color.accentColor
            Image(systemName: "rectangle.stack.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

struct WatchComplicationCircularView: View {
    var body: some View {
        ZStack {
            Color.accentColor
            Image(systemName: "wave.3.forward.circle.fill")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.white)
        }
        .clipShape(Circle())
    }
}

// MARK: - Complication Widget

@main
struct HeresMyCardWatchComplication: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "HeresMyCardWatchComplication", provider: WatchComplicationProvider()) { _ in
            WatchComplicationCircularView()
                .widgetURL(URL(string: "heresmycard://qr"))
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("HeresMyCard")
        .description("Quick-launch your card QR code.")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryCorner,
            .accessoryRectangular
        ])
    }
}
