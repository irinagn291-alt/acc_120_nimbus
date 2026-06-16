import SwiftUI

struct DriftProgramDetail: View {
    @EnvironmentObject private var environment: NimbusContext
    @Environment(\.dismiss) private var dismiss
    let program: TrainingProgram

    @State private var workouts: [Workout] = []
    @State private var refreshToken = UUID()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CloudSpacing.md) {
                header
                progressCard
                weeksSection
                actions
            }
            .padding(CloudSpacing.md)
            .id(refreshToken)
        }
        .background(SoftPalette.background)
        .navigationTitle(program.title)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { workouts = (try? environment.workoutRepository.fetchWorkouts()) ?? [] }
    }

    private var header: some View {
        PuffCard {
            VStack(alignment: .leading, spacing: CloudSpacing.xs) {
                Text(program.goal).font(AiryTypography.title3).foregroundStyle(SoftPalette.textPrimary)
                if let d = program.programDescription, !d.isEmpty {
                    Text(d).font(AiryTypography.body).foregroundStyle(SoftPalette.textSecondary)
                }
                HStack { PuffTag(text: program.status.displayName, color: SoftPalette.success); PuffTag(text: program.difficulty.displayName, color: SoftPalette.secondary) }
            }
        }
    }

    private var progressCard: some View {
        let p = ProgramProgressCalculator.progress(program)
        return PuffCard {
            VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                SectionHeader(title: "Progress")
                ProgressView(value: p.fraction).tint(SoftPalette.primary)
                Text("\(p.completedDays) / \(p.totalDays) days completed").font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
            }
        }
    }

    private var weeksSection: some View {
        VStack(spacing: CloudSpacing.sm) {
            ForEach(program.sortedWeeks) { week in
                PuffCard {
                    VStack(alignment: .leading, spacing: CloudSpacing.xs) {
                        Text(week.title).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
                        ForEach(week.sortedDays) { day in dayRow(day) }
                    }
                }
            }
        }
    }

    private func dayRow(_ day: ProgramDay) -> some View {
        let assigned = workouts.first { $0.id == day.plannedWorkoutId }
        return HStack {
            Button {
                day.isCompleted.toggle()
                try? environment.programRepository.saveProgram(program)
                refreshToken = UUID()
            } label: {
                Image(systemName: day.isCompleted ? "checkmark.circle.fill" : "circle").foregroundStyle(day.isCompleted ? SoftPalette.success : SoftPalette.textMuted)
            }
            .frame(width: 44, height: 44)
            VStack(alignment: .leading) {
                Text(day.title).foregroundStyle(SoftPalette.textPrimary)
                Text(assigned?.title ?? "No workout assigned").font(.caption).foregroundStyle(SoftPalette.textMuted)
            }
            Spacer()
            Menu {
                Button("None") { day.plannedWorkoutId = nil; try? environment.programRepository.saveProgram(program); refreshToken = UUID() }
                ForEach(workouts) { w in
                    Button(w.title) { day.plannedWorkoutId = w.id; try? environment.programRepository.saveProgram(program); refreshToken = UUID() }
                }
            } label: { Image(systemName: "dumbbell.fill").foregroundStyle(SoftPalette.primary) }
        }
    }

    private var actions: some View {
        VStack(spacing: CloudSpacing.sm) {
            HStack(spacing: CloudSpacing.sm) {
                MistButton(title: "Mark Active") { setStatus(.active) }
                MistButton(title: "Pause") { setStatus(.paused) }
            }
            HStack(spacing: CloudSpacing.sm) {
                MistButton(title: "Complete") { setStatus(.completed) }
                MistButton(title: "Add to Calendar", systemImage: SoftGlyphs.calendar) { addToCalendar() }
            }
            Button(role: .destructive) {
                try? environment.programRepository.deleteProgram(program); dismiss()
            } label: { Label("Delete Program", systemImage: SoftGlyphs.delete).frame(maxWidth: .infinity).frame(minHeight: 44) }
                .foregroundStyle(SoftPalette.danger)
        }
    }

    private func setStatus(_ s: ProgramStatus) {
        program.status = s
        try? environment.programRepository.saveProgram(program)
        refreshToken = UUID()
        HapticsManager.success()
    }

    private func addToCalendar() {
        guard let start = program.startDate else { return }
        for week in program.sortedWeeks {
            for day in week.sortedDays where day.plannedWorkoutId != nil {
                let offset = (week.weekIndex - 1) * 7 + (day.dayIndex - 1)
                let date = Calendar.current.date(byAdding: .day, value: offset, to: start) ?? start
                let event = CalendarEvent(title: day.title, eventType: .workout, startDate: date, relatedEntityId: day.plannedWorkoutId)
                try? environment.calendarRepository.saveEvent(event)
            }
        }
        HapticsManager.success()
    }
}
