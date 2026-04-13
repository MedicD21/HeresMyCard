import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - CardActivityWidget
//
// WidgetKit Live Activity widget providing Dynamic Island
// and Lock Screen views for card sharing.

struct CardActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CardShareActivityAttributes.self) { ctx in
            // Lock Screen / Banner view
            LockScreenActivityView(ctx: ctx)
                .containerBackground(.fill.tertiary, for: .widget)
        } dynamicIsland: { ctx in
            DynamicIsland {
                // Expanded
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "wave.3.forward.circle.fill")
                        .foregroundStyle(Color(hex: ctx.attributes.cardAccentHex) ?? .accentColor)
                        .font(.system(size: 22))
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if ctx.state.isComplete {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.system(size: 20))
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(ctx.attributes.cardName)
                            .font(.system(size: 13, weight: .semibold))
                        Text(ctx.state.statusMessage)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if !ctx.state.isComplete && !ctx.state.isError {
                        ProgressView()
                            .scaleEffect(0.7)
                            .tint(Color(hex: ctx.attributes.cardAccentHex) ?? .accentColor)
                    }
                }
            } compactLeading: {
                Image(systemName: "wave.3.forward.circle.fill")
                    .foregroundStyle(Color(hex: ctx.attributes.cardAccentHex) ?? .accentColor)
                    .font(.system(size: 14))
            } compactTrailing: {
                Text(ctx.state.isComplete ? "Done" : "…")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(ctx.state.isComplete ? .green : .primary)
            } minimal: {
                Image(systemName: ctx.state.isComplete ? "checkmark.circle.fill" : "wave.3.forward.circle")
                    .foregroundStyle(ctx.state.isComplete ? .green
                                     : (Color(hex: ctx.attributes.cardAccentHex) ?? .accentColor))
            }
        }
    }
}

// MARK: - Lock Screen View

struct LockScreenActivityView: View {
    let ctx: ActivityViewContext<CardShareActivityAttributes>

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill((Color(hex: ctx.attributes.cardAccentHex) ?? .accentColor).opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: ctx.state.isComplete ? "checkmark.circle.fill" : "wave.3.forward.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(ctx.state.isComplete ? .green
                                     : (Color(hex: ctx.attributes.cardAccentHex) ?? .accentColor))
                    .symbolEffect(.pulse, isActive: !ctx.state.isComplete && !ctx.state.isError)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(ctx.attributes.cardName)
                    .font(.system(size: 15, weight: .semibold))
                Text(ctx.state.statusMessage)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}
