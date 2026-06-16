import SwiftUI

struct BreezeWorkoutDetail: View {
    @EnvironmentObject private var environment: NimbusContext
    @Environment(\.dismiss) private var dismiss

    let workout: Workout

    @State private var showEditor = false
    @State private var showExecution = false
    @State private var showAddToCalendar = false
    @State private var confirmDelete = false
    @State private var recentSessions: [WorkoutSession] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CloudSpacing.md) {
                header
                if let desc = workout.workoutDescription, !desc.isEmpty {
                    PuffCard { Text(desc).font(AiryTypography.body).foregroundStyle(SoftPalette.textSecondary) }
                }
                infoCard
                exercisesCard
                recentCard
                actions
            }
            .padding(CloudSpacing.md)
        }
        .background(SoftPalette.background)
        .navigationTitle(workout.title)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showExecution, onDismiss: reload) {
            BreezeActiveSession(workout: workout)
        }
        .sheet(isPresented: $showEditor) { BreezeWorkoutEditor(workout: workout) }
        .sheet(isPresented: $showAddToCalendar) { SkyEventEditor(event: nil, defaultDate: .now) }
        .confirmationDialog("Delete Workout?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete Workout", role: .destructive) {
                try? environment.workoutRepository.deleteWorkout(workout); dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
        .onAppear(perform: reload)
    }

    private var header: some View {
        HStack {
            Image(systemName: workout.type.icon).font(.largeTitle).foregroundStyle(SoftPalette.primary)
            VStack(alignment: .leading) {
                Text(workout.type.displayName).font(AiryTypography.title3).foregroundStyle(SoftPalette.textPrimary)
                PuffTag(text: workout.difficulty.displayName, color: SoftPalette.secondary)
            }
            Spacer()
        }
    }

    private var infoCard: some View {
        PuffCard {
            HStack {
                infoItem("\(workout.estimatedDurationMinutes)", "Minutes")
                infoItem("\(workout.exercises.count)", "Exercises")
                infoItem(workout.goal ?? "—", "Goal")
            }
        }
    }

    private var exercisesCard: some View {
        PuffCard {
            VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                SectionHeader(title: "Exercises")
                if workout.exercises.isEmpty {
                    Text("No exercises").foregroundStyle(SoftPalette.textMuted)
                }
                ForEach(workout.sortedExercises) { ex in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ex.name).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
                        Text(detail(ex)).font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private func detail(_ ex: WorkoutExercise) -> String {
        var parts = ["\(ex.muscleGroup.displayName)", "\(ex.sets) sets"]
        if let reps = ex.reps { parts.append("\(reps) reps") }
        if let w = ex.weightKg { parts.append("\(NumberFormatterUtils.decimal(w)) kg") }
        return parts.joined(separator: " • ")
    }

    private var recentCard: some View {
        PuffCard {
            VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                SectionHeader(title: "Recent Sessions")
                if recentSessions.isEmpty {
                    Text("No sessions yet").foregroundStyle(SoftPalette.textMuted)
                }
                ForEach(recentSessions.prefix(5)) { s in
                    HStack {
                        Text(DateUtils.string(s.startedAt, DateUtils.shortDay)).foregroundStyle(SoftPalette.textPrimary)
                        Spacer()
                        Text(NumberFormatterUtils.durationMinutes(s.durationSeconds / 60)).foregroundStyle(SoftPalette.textMuted)
                        Text("vol \(NumberFormatterUtils.int(s.totalVolume))").font(.caption).foregroundStyle(SoftPalette.textMuted)
                    }
                    .font(AiryTypography.body)
                }
            }
        }
    }

    private var actions: some View {
        VStack(spacing: CloudSpacing.sm) {
            CloudButton(title: "Start Workout", systemImage: "play.fill") { showExecution = true }
            HStack(spacing: CloudSpacing.sm) {
                MistButton(title: "Edit", systemImage: SoftGlyphs.edit) { showEditor = true }
                MistButton(title: "Add to Calendar", systemImage: SoftGlyphs.calendar) { showAddToCalendar = true }
            }
            Button(role: .destructive) { confirmDelete = true } label: {
                Label("Delete Workout", systemImage: SoftGlyphs.delete).frame(maxWidth: .infinity).frame(minHeight: 44)
            }
            .foregroundStyle(SoftPalette.danger)
        }
    }

    private func infoItem(_ value: String, _ label: String) -> some View {
        VStack {
            Text(value).font(AiryTypography.title3).foregroundStyle(SoftPalette.textPrimary).lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private func reload() {
        let all = (try? environment.workoutRepository.fetchAllSessions()) ?? []
        recentSessions = all.filter { $0.workoutId == workout.id }
    }
}
