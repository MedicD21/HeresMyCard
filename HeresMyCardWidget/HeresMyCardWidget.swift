import WidgetKit
import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - Timeline Entry

struct CardWidgetEntry: TimelineEntry {
    let date: Date
    let card: BusinessCard
    let qrImage: UIImage?
}

// MARK: - Timeline Provider

struct CardWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> CardWidgetEntry {
        CardWidgetEntry(date: .now, card: .sample, qrImage: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (CardWidgetEntry) -> Void) {
        let card = WidgetSharedStore.primaryCard
        let entry = CardWidgetEntry(date: .now, card: card, qrImage: generateQR(for: card))
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CardWidgetEntry>) -> Void) {
        let card  = WidgetSharedStore.primaryCard
        let entry = CardWidgetEntry(date: .now, card: card, qrImage: generateQR(for: card))
        // Refresh every hour (card data rarely changes)
        let next  = Calendar.current.date(byAdding: .hour, value: 1, to: .now)!
        let timeline = Timeline(entries: [entry], policy: .after(next))
        completion(timeline)
    }

    // MARK: - QR Generation (in-process for widget)

    private func generateQR(for card: BusinessCard) -> UIImage? {
        guard let data = card.vCardString.data(using: .utf8) else { return nil }

        let filter = CIFilter.qrCodeGenerator()
        filter.message = data
        filter.correctionLevel = "M"

        guard let ciImage = filter.outputImage else { return nil }
        let scaled = ciImage.transformed(by: CGAffineTransform(scaleX: 8, y: 8))

        // Color the QR: foreground = accent, background = white
        let colorFilter = CIFilter.falseColor()
        colorFilter.inputImage = scaled
        colorFilter.color0 = CIColor.white
        colorFilter.color1 = CIColor(color: UIColor(card.accentColor))
        guard let colored = colorFilter.outputImage else { return nil }

        let ctx = CIContext()
        guard let cg = ctx.createCGImage(colored, from: colored.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}

// MARK: - Widget Views

// ─────────────────────────────────────────────────────────────
// SMALL: QR code + name
// ─────────────────────────────────────────────────────────────

struct SmallCardWidgetView: View {
    let entry: CardWidgetEntry

    var body: some View {
        ZStack {
            Color(.systemBackground)

            VStack(spacing: 6) {
                if let qr = entry.qrImage {
                    Image(uiImage: qr)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 90, maxHeight: 90)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                } else {
                    Image(systemName: "qrcode")
                        .font(.system(size: 48))
                        .foregroundStyle(entry.card.accentColor)
                }

                Text(entry.card.name.isEmpty ? "Your Card" : entry.card.name)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                if !entry.card.title.isEmpty {
                    Text(entry.card.title)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .padding(12)
        }
        .widgetURL(URL(string: "heresmycard://qr"))
    }
}

// ─────────────────────────────────────────────────────────────
// MEDIUM: Card preview left, QR + info right
// ─────────────────────────────────────────────────────────────

struct MediumCardWidgetView: View {
    let entry: CardWidgetEntry

    var body: some View {
        HStack(spacing: 0) {
            // Left: Card template thumbnail
            CardRenderView(card: entry.card, isPreview: true)
                .padding(12)
                .frame(maxWidth: .infinity)
                .widgetURL(URL(string: "heresmycard://card/\(entry.card.id.uuidString)"))

            Divider()
                .padding(.vertical, 16)

            // Right: QR + contact snippets
            VStack(alignment: .leading, spacing: 6) {
                if let qr = entry.qrImage {
                    Image(uiImage: qr)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }

                if !entry.card.email.isEmpty {
                    Label(entry.card.email, systemImage: "envelope.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if !entry.card.phone.isEmpty {
                    Label(entry.card.phone, systemImage: "phone.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.vertical, 14)
            .padding(.trailing, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .widgetURL(URL(string: "heresmycard://qr"))
    }
}

// ─────────────────────────────────────────────────────────────
// LARGE: Full card + QR + all contact fields
// ─────────────────────────────────────────────────────────────

struct LargeCardWidgetView: View {
    let entry: CardWidgetEntry

    var body: some View {
        VStack(spacing: 0) {
            // Top: Card render
            CardRenderView(card: entry.card, isPreview: false)
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .shadow(color: entry.card.accentColor.opacity(0.2), radius: 12, x: 0, y: 4)

            // Bottom: Details + QR
            HStack(alignment: .top, spacing: 16) {
                // Contact details
                VStack(alignment: .leading, spacing: 8) {
                    if !entry.card.email.isEmpty {
                        contactRow("envelope.fill", entry.card.email)
                    }
                    if !entry.card.phone.isEmpty {
                        contactRow("phone.fill", entry.card.phone)
                    }
                    if !entry.card.website.isEmpty {
                        contactRow("globe", entry.card.website)
                    }
                    ForEach(entry.card.customFields.prefix(2)) { field in
                        if !field.value.isEmpty {
                            contactRow(field.icon, field.value)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // QR Code
                if let qr = entry.qrImage {
                    Image(uiImage: qr)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .shadow(color: entry.card.accentColor.opacity(0.25), radius: 6)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .widgetURL(URL(string: "heresmycard://card/\(entry.card.id.uuidString)"))
    }

    private func contactRow(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(entry.card.accentColor)
                .frame(width: 14)
            Text(text)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}

// ─────────────────────────────────────────────────────────────
// LOCK SCREEN ACCESSORY (circular): Initials + accent
// ─────────────────────────────────────────────────────────────

struct LockScreenCardWidget: View {
    let entry: CardWidgetEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            let initials = entry.card.name
                .split(separator: " ")
                .compactMap { $0.first }
                .prefix(2)
                .map(String.init)
                .joined()

            Text(initials.isEmpty ? "?" : initials)
                .font(.system(size: 18, weight: .bold))
                .widgetAccentable()
        }
        .widgetURL(URL(string: "heresmycard://qr"))
    }
}

// MARK: - Widget Bundle

@main
struct HeresMyCardWidgetBundle: WidgetBundle {
    var body: some Widget {
        HeresMyCardHomeWidget()
        HeresMyCardLockScreenWidget()
    }
}

// MARK: - Home Screen Widget

struct HeresMyCardHomeWidget: Widget {
    let kind = "HeresMyCardHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CardWidgetProvider()) { entry in
            HeresMyCardWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("My Card")
        .description("Shows your primary business card and QR code.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

// MARK: - Lock Screen Widget

struct HeresMyCardLockScreenWidget: Widget {
    let kind = "HeresMyCardLockScreenWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CardWidgetProvider()) { entry in
            LockScreenCardWidget(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("My Card (Lock Screen)")
        .description("Quick-tap to open your card from the lock screen.")
        .supportedFamilies([.accessoryCircular])
    }
}

// MARK: - Entry Router

struct HeresMyCardWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: CardWidgetEntry

    var body: some View {
        switch family {
        case .systemSmall:  SmallCardWidgetView(entry: entry)
        case .systemMedium: MediumCardWidgetView(entry: entry)
        case .systemLarge:  LargeCardWidgetView(entry: entry)
        default:            SmallCardWidgetView(entry: entry)
        }
    }
}

// MARK: - Preview

#Preview(as: .systemSmall) {
    HeresMyCardHomeWidget()
} timeline: {
    CardWidgetEntry(date: .now, card: .sample, qrImage: nil)
}

#Preview(as: .systemMedium) {
    HeresMyCardHomeWidget()
} timeline: {
    CardWidgetEntry(date: .now, card: .sample, qrImage: nil)
}
