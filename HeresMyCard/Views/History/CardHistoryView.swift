import SwiftUI

// MARK: - CardHistoryView

struct CardHistoryView: View {
    let card: BusinessCard
    @Environment(CardStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var selectedVersion: CardVersion?
    @State private var showRestoreAlert = false
    @State private var showLabelEditor  = false
    @State private var editingVersion: CardVersion?
    @State private var labelText = ""

    private var versions: [CardVersion] { store.versionsFor(card) }

    var body: some View {
        NavigationStack {
            Group {
                if versions.isEmpty {
                    emptyState
                } else {
                    versionList
                }
            }
            .navigationTitle("Version History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Restore This Version?", isPresented: $showRestoreAlert, presenting: selectedVersion) { v in
                Button("Restore") {
                    store.restoreVersion(v)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: { v in
                Text("This will overwrite your current \"\(card.displayName)\" with the version from \(v.autoLabel). Your current version will be saved first.")
            }
            .sheet(isPresented: $showLabelEditor) {
                labelEditorSheet
            }
        }
    }

    // MARK: - List

    private var versionList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(versions) { version in
                    versionRow(version)
                }
            }
            .padding(AppTheme.Spacing.md)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func versionRow(_ version: CardVersion) -> some View {
        HStack(spacing: AppTheme.Spacing.md) {
            // Card thumbnail
            CardRenderView(card: version.snapshot, isPreview: true)
                .frame(width: 120)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .shadow(color: .black.opacity(0.08), radius: 6)

            VStack(alignment: .leading, spacing: 6) {
                Text(version.label.isEmpty ? version.autoLabel : version.label)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(2)

                Text(version.savedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // Diff summary
                diffSummary(version.snapshot)

                Spacer(minLength: 0)

                HStack(spacing: 8) {
                    Button {
                        selectedVersion = version
                        showRestoreAlert = true
                    } label: {
                        Label("Restore", systemImage: "arrow.uturn.backward")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.accentColor)
                    }
                    .buttonStyle(.plain)

                    Button {
                        editingVersion = version
                        labelText = version.label
                        showLabelEditor = true
                    } label: {
                        Image(systemName: "pencil.circle")
                            .font(.system(size: 16))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 6)

            Spacer()
        }
        .padding(AppTheme.Spacing.sm)
        .cardSurface()
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                store.deleteVersion(version)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func diffSummary(_ snapshot: BusinessCard) -> some View {
        let changes = findChanges(from: snapshot, to: card)
        return Group {
            if changes.isEmpty {
                Text("No visible changes").font(.caption).foregroundStyle(.tertiary)
            } else {
                Text(changes.prefix(2).joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
    }

    private func findChanges(from old: BusinessCard, to new: BusinessCard) -> [String] {
        var changes: [String] = []
        if old.name    != new.name    { changes.append("Name") }
        if old.title   != new.title   { changes.append("Title") }
        if old.company != new.company { changes.append("Company") }
        if old.email   != new.email   { changes.append("Email") }
        if old.phone   != new.phone   { changes.append("Phone") }
        if old.website != new.website { changes.append("Website") }
        if old.template != new.template { changes.append("Template") }
        if old.accentColorHex != new.accentColorHex { changes.append("Color") }
        return changes
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Spacer()
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 52, weight: .light))
                .foregroundStyle(.secondary)
            VStack(spacing: 6) {
                Text("No History Yet")
                    .font(.headline)
                Text("Versions are saved automatically each time\nyou edit and save this card.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
        }
    }

    // MARK: - Label Editor Sheet

    private var labelEditorSheet: some View {
        NavigationStack {
            Form {
                Section("Label") {
                    TextField("e.g. Before job change", text: $labelText)
                }
            }
            .navigationTitle("Name This Version")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showLabelEditor = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let v = editingVersion,
                           let idx = store.versions[v.cardId]?.firstIndex(where: { $0.id == v.id }) {
                            store.versions[v.cardId]?[idx].label = labelText
                        }
                        showLabelEditor = false
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    CardHistoryView(card: .sample).environment(CardStore())
}
