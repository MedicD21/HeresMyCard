import SwiftUI

// MARK: - QRCustomizationPanel

struct QRCustomizationPanel: View {
    @Binding var customization: QRCustomization
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                // MARK: Colors
                Section("Colors") {
                    colorRow(label: "Foreground", hex: $customization.foregroundColorHex,
                             swatches: darkSwatches)
                    colorRow(label: "Background", hex: $customization.backgroundColorHex,
                             swatches: lightSwatches)
                }

                // MARK: Style
                Section("Style") {
                    Picker("Corner Style", selection: $customization.cornerStyle) {
                        ForEach(QRCustomization.CornerStyle.allCases) { style in
                            Label(style.displayName, systemImage: style.sfSymbol).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))

                    Toggle("Include Logo", isOn: $customization.includesLogo)
                }

                // MARK: Quality
                Section("Error Correction") {
                    Picker("Level", selection: $customization.errorCorrection) {
                        ForEach(QRCustomization.ErrorCorrection.allCases) { level in
                            Text(level.displayName).tag(level)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                // MARK: Size
                Section("Size") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Resolution")
                            Spacer()
                            Text("\(Int(customization.size)) pt")
                                .font(.system(.subheadline, design: .monospaced))
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $customization.size, in: 120...400, step: 10)
                            .tint(Color.accentColor)
                    }
                }

                // MARK: Reset
                Section {
                    Button(role: .destructive) {
                        withAnimation { customization = QRCustomization() }
                    } label: {
                        Label("Reset to Defaults", systemImage: "arrow.uturn.backward")
                    }
                }
            }
            .navigationTitle("Customize QR")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Color Row

    private func colorRow(label: String, hex: Binding<String>, swatches: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(label)
                    .font(.system(size: 15))
                Spacer()
                ColorPicker("", selection: Binding(
                    get: { Color(hex: hex.wrappedValue) ?? .black },
                    set: { hex.wrappedValue = $0.hexString }
                ), supportsOpacity: false)
                .labelsHidden()
                .frame(height: 32)
            }

            // Quick swatches
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(swatches, id: \.1) { (_, swatchHex) in
                        let isSelected = hex.wrappedValue.lowercased() == swatchHex.lowercased()
                        Button {
                            hex.wrappedValue = swatchHex
                        } label: {
                            Circle()
                                .fill(Color(hex: swatchHex) ?? .gray)
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Circle().stroke(Color(.systemBackground), lineWidth: isSelected ? 2 : 0)
                                )
                                .overlay(
                                    Circle().stroke(Color(hex: swatchHex)!.opacity(0.6), lineWidth: isSelected ? 3 : 0)
                                )
                                .overlay(
                                    isSelected ? Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(.white) : nil
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Swatches

    private let darkSwatches: [(String, String)] = [
        ("Black",   "#000000"),
        ("Navy",    "#1A1A2E"),
        ("Indigo",  "#3A0CA3"),
        ("Purple",  "#7B2D8B"),
        ("Dark Red","#8B0000"),
        ("Forest",  "#1B4332"),
        ("Teal",    "#005F73"),
        ("Graphite","#2C2C2E")
    ]

    private let lightSwatches: [(String, String)] = [
        ("White",   "#FFFFFF"),
        ("Cream",   "#FDFCFB"),
        ("Light Gray","#F2F2F7"),
        ("Pale Blue","#EFF6FF"),
        ("Pale Grn","#F0FDF4"),
        ("Pale Ylw","#FEFCE8"),
        ("Pale Pnk","#FFF1F2"),
        ("Warm Gray","#FAF9F6")
    ]
}

#Preview {
    QRCustomizationPanel(customization: .constant(QRCustomization()))
}
