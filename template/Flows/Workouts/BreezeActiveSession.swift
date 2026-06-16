import SwiftUI

@MainActor
final class BreezeActiveSessionModel: ObservableObject {
    struct ExerciseBlock: Identifiable {
        let id = UUID()
        let name: String
        let muscleGroup: MuscleGroup
        var sets: [PerformedSet]
    }

    @Published var blocks: [ExerciseBlock] = []
    @Published var currentIndex = 0
    @Published var elapsed = 0
    @Published var restRemaining = 0

    let workout: Workout
    let startedAt = Date.now
    private var timer: Timer?

    init(workout: Workout) {
        self.workout = workout
        blocks = workout.sortedExercises.map { ex in
            let sets = (0..<max(ex.sets, 1)).map { i in
                PerformedSet(exerciseName: ex.name, muscleGroup: ex.muscleGroup, setIndex: i, reps: ex.reps, weightKg: ex.weightKg, durationSeconds: ex.durationSeconds, distanceMeters: ex.distanceMeters, rpe: ex.rpe)
            }
            return ExerciseBlock(name: ex.name, muscleGroup: ex.muscleGroup, sets: sets)
        }
    }

    var current: ExerciseBlock? { blocks.indices.contains(currentIndex) ? blocks[currentIndex] : nil }
    var completedSetsCount: Int { blocks.flatMap { $0.sets }.filter { $0.isCompleted }.count }
    var totalVolume: Double { blocks.flatMap { $0.sets }.filter { $0.isCompleted }.reduce(0) { $0 + WorkoutVolumeCalculator.volume(for: $1) } }

    func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.elapsed += 1
                if self.restRemaining > 0 { self.restRemaining -= 1 }
            }
        }
    }
    func stop() { timer?.invalidate(); timer = nil }

    func toggle(blockIndex: Int, setIndex: Int, restSeconds: Int) {
        guard blocks.indices.contains(blockIndex), blocks[blockIndex].sets.indices.contains(setIndex) else { return }
        let set = blocks[blockIndex].sets[setIndex]
        set.isCompleted.toggle()
        set.completedAt = set.isCompleted ? .now : nil
        if set.isCompleted { restRemaining = restSeconds; HapticsManager.light() }
        objectWillChange.send()
    }

    func buildSession() -> WorkoutSession {
        let session = WorkoutSession(workoutId: workout.id, workoutTitle: workout.title, startedAt: startedAt)
        session.endedAt = .now
        session.durationSeconds = elapsed
        session.status = .completed
        session.performedSets = blocks.flatMap { $0.sets }
        let completed = session.performedSets.filter { $0.isCompleted }
        session.completedSetsCount = completed.count
        session.completedExercisesCount = Set(completed.map { $0.exerciseName }).count
        session.totalVolume = completed.reduce(0) { $0 + WorkoutVolumeCalculator.volume(for: $1) }
        return session
    }
}

struct BreezeActiveSession: View {
    @EnvironmentObject private var environment: NimbusContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm: BreezeActiveSessionModel

    @State private var showExitDialog = false
    @State private var summary: WorkoutSession?
    @State private var sessionNotes = ""

    init(workout: Workout) {
        _vm = StateObject(wrappedValue: BreezeActiveSessionModel(workout: workout))
    }

    var body: some View {
        ZStack {
            SoftPalette.background.ignoresSafeArea()
            if let summary {
                summaryView(summary)
            } else {
                executionView
            }
        }
        .onAppear { vm.start() }
        .onDisappear { vm.stop() }
        .confirmationDialog("Exit Workout?", isPresented: $showExitDialog, titleVisibility: .visible) {
            Button("Save and Exit") { saveSession(); dismiss() }
            Button("Discard Workout", role: .destructive) { dismiss() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var executionView: some View {
        VStack(spacing: 0) {
            HStack {
                Button { showExitDialog = true } label: { Image(systemName: "xmark").font(.title3) }
                    .accessibilityLabel("Close")
                Spacer()
                Text(vm.workout.title).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
                Spacer()
                Text(NumberFormatterUtils.duration(seconds: vm.elapsed)).font(AiryTypography.title3.monospacedDigit()).foregroundStyle(SoftPalette.primary)
            }
            .padding(CloudSpacing.md)

            ScrollView {
                VStack(spacing: CloudSpacing.md) {
                    if let block = vm.current {
                        currentExerciseCard(block)
                    }
                    if vm.restRemaining > 0 { restCard }
                }
                .padding(CloudSpacing.md)
            }

            navBar
        }
    }

    private func currentExerciseCard(_ block: BreezeActiveSessionModel.ExerciseBlock) -> some View {
        PuffCard {
            VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                Text("Exercise \(vm.currentIndex + 1) of \(vm.blocks.count)").font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
                Text(block.name).font(AiryTypography.title2).foregroundStyle(SoftPalette.textPrimary)
                Text(block.muscleGroup.displayName).font(AiryTypography.caption).foregroundStyle(SoftPalette.textSecondary)
                Divider().overlay(SoftPalette.textMuted)
                ForEach(Array(block.sets.enumerated()), id: \.element.id) { idx, set in
                    setRow(blockIndex: vm.currentIndex, setIndex: idx, set: set)
                }
            }
        }
    }

    private func setRow(blockIndex: Int, setIndex: Int, set: PerformedSet) -> some View {
        HStack(spacing: CloudSpacing.sm) {
            Text("Set \(setIndex + 1)").font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textSecondary).frame(width: 56, alignment: .leading)
            TextField("reps", value: bindingReps(blockIndex, setIndex), format: .number)
                .keyboardType(.numberPad).frame(width: 56).multilineTextAlignment(.center)
                .padding(8).background(SoftPalette.elevatedSurface).clipShape(RoundedRectangle(cornerRadius: 8))
            TextField("kg", value: bindingWeight(blockIndex, setIndex), format: .number)
                .keyboardType(.decimalPad).frame(width: 64).multilineTextAlignment(.center)
                .padding(8).background(SoftPalette.elevatedSurface).clipShape(RoundedRectangle(cornerRadius: 8))
            Spacer()
            Button {
                let rest = vm.workout.sortedExercises.indices.contains(blockIndex) ? vm.workout.sortedExercises[blockIndex].restSeconds : 90
                vm.toggle(blockIndex: blockIndex, setIndex: setIndex, restSeconds: rest)
            } label: {
                Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2).foregroundStyle(set.isCompleted ? SoftPalette.success : SoftPalette.textMuted)
            }
            .frame(width: 44, height: 44)
            .accessibilityLabel(set.isCompleted ? "Completed set" : "Mark set complete")
        }
    }

    private var restCard: some View {
        PuffCard {
            HStack {
                Image(systemName: "timer").foregroundStyle(SoftPalette.secondary)
                Text("Rest").foregroundStyle(SoftPalette.textPrimary)
                Spacer()
                Text(NumberFormatterUtils.duration(seconds: vm.restRemaining)).font(AiryTypography.title3.monospacedDigit()).foregroundStyle(SoftPalette.secondary)
                Button("Skip") { vm.restRemaining = 0 }.foregroundStyle(SoftPalette.textMuted)
            }
        }
    }

    private var navBar: some View {
        VStack(spacing: CloudSpacing.sm) {
            HStack(spacing: CloudSpacing.sm) {
                MistButton(title: "Previous", systemImage: "chevron.left") {
                    if vm.currentIndex > 0 { vm.currentIndex -= 1 }
                }
                MistButton(title: "Next", systemImage: "chevron.right") {
                    if vm.currentIndex < vm.blocks.count - 1 { vm.currentIndex += 1 }
                }
            }
            CloudButton(title: "Finish Workout", systemImage: "flag.checkered") {
                summary = vm.buildSession()
            }
        }
        .padding(CloudSpacing.md)
    }

    private func summaryView(_ session: WorkoutSession) -> some View {
        ScrollView {
            VStack(spacing: CloudSpacing.md) {
                Image(systemName: "checkmark.seal.fill").font(.system(size: 64)).foregroundStyle(SoftPalette.success)
                Text("Workout Complete").font(AiryTypography.title1).foregroundStyle(SoftPalette.textPrimary)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: CloudSpacing.sm) {
                    FloatMetric(title: "Duration", value: NumberFormatterUtils.duration(seconds: session.durationSeconds), color: SoftPalette.primary, icon: "clock.fill")
                    FloatMetric(title: "Sets", value: "\(session.completedSetsCount)", color: SoftPalette.secondary, icon: "list.number")
                    FloatMetric(title: "Exercises", value: "\(session.completedExercisesCount)", color: SoftPalette.accent, icon: SoftGlyphs.workouts)
                    FloatMetric(title: "Volume", value: NumberFormatterUtils.int(session.totalVolume), color: SoftPalette.info, icon: "scalemass")
                }
                PuffCard {
                    VStack(alignment: .leading) {
                        Text("Notes").font(AiryTypography.captionMedium).foregroundStyle(SoftPalette.textSecondary)
                        TextField("How did it go?", text: $sessionNotes, axis: .vertical).lineLimit(2...4)
                    }
                }
                CloudButton(title: "Save Workout", systemImage: "square.and.arrow.down") {
                    saveSession(session); dismiss()
                }
            }
            .padding(CloudSpacing.md)
        }
    }

    private func bindingReps(_ b: Int, _ s: Int) -> Binding<Int?> {
        Binding(get: { vm.blocks[b].sets[s].reps }, set: { vm.blocks[b].sets[s].reps = $0 })
    }
    private func bindingWeight(_ b: Int, _ s: Int) -> Binding<Double?> {
        Binding(get: { vm.blocks[b].sets[s].weightKg }, set: { vm.blocks[b].sets[s].weightKg = $0 })
    }

    private func saveSession(_ provided: WorkoutSession? = nil) {
        let session = provided ?? vm.buildSession()
        session.notes = sessionNotes.isEmpty ? nil : sessionNotes
        try? environment.workoutRepository.saveSession(session)
        vm.workout.lastPerformedAt = .now
        try? environment.workoutRepository.saveWorkout(vm.workout)
        HapticsManager.success()
    }
}
