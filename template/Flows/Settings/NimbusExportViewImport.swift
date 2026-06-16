import SwiftUI
import UniformTypeIdentifiers

struct NimbusExportView: View {
    @EnvironmentObject private var environment: NimbusContext
    @State private var exportURL: URL?
    @State private var error: String?

    var body: some View {
        ScrollView {
            VStack(spacing: CloudSpacing.md) {
                Image(systemName: SoftGlyphs.export).font(.system(size: 56)).foregroundStyle(SoftPalette.primary)
                Text("Export Your Data").font(AiryTypography.title2).foregroundStyle(SoftPalette.textPrimary)
                Text("Create a local JSON backup of your workouts, nutrition, books, goals, and settings.")
                    .font(AiryTypography.body).foregroundStyle(SoftPalette.textSecondary).multilineTextAlignment(.center)
                if let url = exportURL {
                    ShareLink(item: url) {
                        Label("Share Backup", systemImage: "square.and.arrow.up").font(.headline).frame(maxWidth: .infinity).frame(minHeight: 52)
                            .background(SoftPalette.primary).foregroundStyle(.black).clipShape(RoundedRectangle(cornerRadius: PillRadius.md))
                    }
                }
                CloudButton(title: "Export Data", systemImage: SoftGlyphs.export) { export() }
                if let error { Text(error).font(AiryTypography.caption).foregroundStyle(SoftPalette.danger) }
            }
            .padding(CloudSpacing.lg)
        }
        .background(SoftPalette.background)
        .navigationTitle("Data Export")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
    }

    private func export() {
        do { exportURL = try environment.exportImportService.writeExport(); HapticsManager.success() }
        catch { self.error = "Export failed." }
    }
}

struct NimbusImportView: View {
    @EnvironmentObject private var environment: NimbusContext
    @State private var showPicker = false
    @State private var backup: BackupFile?
    @State private var preview: ImportPreview?
    @State private var mode: ImportMode = .merge
    @State private var error: String?
    @State private var done = false

    var body: some View {
        ScrollView {
            VStack(spacing: CloudSpacing.md) {
                Image(systemName: SoftGlyphs.importIcon).font(.system(size: 56)).foregroundStyle(SoftPalette.secondary)
                Text("Import Data").font(AiryTypography.title2).foregroundStyle(SoftPalette.textPrimary)
                Text("Restore a JSON backup created by Nimbus.")
                    .font(AiryTypography.body).foregroundStyle(SoftPalette.textSecondary).multilineTextAlignment(.center)

                if let preview {
                    PuffCard {
                        VStack(alignment: .leading, spacing: CloudSpacing.xs) {
                            SectionHeader(title: "Preview")
                            previewRow("Workouts", preview.workouts)
                            previewRow("Workout Sessions", preview.workoutSessions)
                            previewRow("Foods", preview.foods)
                            previewRow("Meals", preview.meals)
                            previewRow("Books", preview.books)
                            previewRow("Goals", preview.goals)
                            previewRow("Body Measurements", preview.bodyMeasurements)
                            previewRow("Calendar Events", preview.calendarEvents)
                        }
                    }
                    Picker("Mode", selection: $mode) {
                        Text("Merge with existing data").tag(ImportMode.merge)
                        Text("Replace all data").tag(ImportMode.replaceAll)
                    }.pickerStyle(.inline)
                    CloudButton(title: "Confirm Import") { confirm() }
                } else {
                    CloudButton(title: "Select JSON File", systemImage: "doc") { showPicker = true }
                }

                if done { Label("Import complete", systemImage: SoftGlyphs.success).foregroundStyle(SoftPalette.success) }
                if let error { Text(error).font(AiryTypography.caption).foregroundStyle(SoftPalette.danger) }
            }
            .padding(CloudSpacing.lg)
        }
        .background(SoftPalette.background)
        .navigationTitle("Data Import")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .fileImporter(isPresented: $showPicker, allowedContentTypes: [.json]) { result in
            handle(result)
        }
    }

    private func previewRow(_ title: String, _ count: Int) -> some View {
        HStack { Text(title).foregroundStyle(SoftPalette.textSecondary); Spacer(); Text("\(count)").foregroundStyle(SoftPalette.textPrimary) }
    }

    private func handle(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let access = url.startAccessingSecurityScopedResource()
            defer { if access { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url)
            let parsed = try environment.exportImportService.decode(data)
            backup = parsed
            preview = environment.exportImportService.preview(parsed)
            error = nil
        } catch let e as ExportImportError {
            error = e.errorDescription
        } catch {
            self.error = "Failed to read the backup file."
        }
    }

    private func confirm() {
        guard let backup else { return }
        do { try environment.exportImportService.performImport(backup, mode: mode); done = true; preview = nil; HapticsManager.success() }
        catch { self.error = "Import failed." }
    }
}
