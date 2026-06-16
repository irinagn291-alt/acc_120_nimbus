import SwiftUI

struct BreezeHistoryList: View {
    @EnvironmentObject private var environment: NimbusContext
    @State private var sessions: [WorkoutSession] = []

    var body: some View {
        Group {
            if sessions.isEmpty {
                MistyEmptyView(systemImage: "clock.arrow.circlepath", title: "No history yet", message: "Complete a workout to see it here.")
            } else {
                List {
                    ForEach(sessions) { s in
                        VStack(alignment: .leading, spacing: CloudSpacing.xs) {
                            HStack {
                                Text(s.workoutTitle).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
                                Spacer()
                                PuffTag(text: s.status.displayName, color: SoftPalette.success)
                            }
                            Text(DateUtils.string(s.startedAt)).font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
                            HStack(spacing: CloudSpacing.md) {
                                Label(NumberFormatterUtils.durationMinutes(s.durationSeconds / 60), systemImage: "clock")
                                Label("\(s.completedSetsCount) sets", systemImage: "list.number")
                                Label("vol \(NumberFormatterUtils.int(s.totalVolume))", systemImage: "scalemass")
                            }
                            .font(AiryTypography.caption).foregroundStyle(SoftPalette.textSecondary)
                        }
                        .listRowBackground(SoftPalette.surface)
                        .swipeActions {
                            Button(role: .destructive) {
                                try? environment.workoutRepository.deleteSession(s); reload()
                            } label: { Label("Delete", systemImage: SoftGlyphs.delete) }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .background(SoftPalette.background)
        .navigationTitle("Workout History")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .onAppear(perform: reload)
    }

    private func reload() {
        sessions = (try? environment.workoutRepository.fetchAllSessions()) ?? []
    }
}
