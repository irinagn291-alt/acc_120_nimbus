import SwiftUI

struct BreezeWorkoutList: View {
    @EnvironmentObject private var environment: NimbusContext

    enum SortOption: String, CaseIterable, Identifiable {
        case recent = "Recent", duration = "Duration", difficulty = "Difficulty"
        var id: String { rawValue }
    }

    @State private var workouts: [Workout] = []
    @State private var query = ""
    @State private var typeFilter: WorkoutType?
    @State private var sort: SortOption = .recent
    @State private var showEditor = false

    private var filtered: [Workout] {
        var list = workouts
        if !query.isEmpty { list = list.filter { $0.title.localizedCaseInsensitiveContains(query) } }
        if let typeFilter { list = list.filter { $0.type == typeFilter } }
        switch sort {
        case .recent: list.sort { $0.updatedAt > $1.updatedAt }
        case .duration: list.sort { $0.estimatedDurationMinutes > $1.estimatedDurationMinutes }
        case .difficulty: list.sort { $0.difficulty.rawValue < $1.difficulty.rawValue }
        }
        return list
    }

    var body: some View {
        Group {
            if workouts.isEmpty {
                MistyEmptyView(systemImage: SoftGlyphs.workouts, title: "No workouts yet", message: "Create your first workout and add it to your calendar.", actionTitle: "Create Workout") { showEditor = true }
            } else {
                List {
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                filterChip("All", isOn: typeFilter == nil) { typeFilter = nil }
                                ForEach(WorkoutType.allCases) { t in
                                    filterChip(t.displayName, isOn: typeFilter == t) { typeFilter = t }
                                }
                            }
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                    }
                    ForEach(filtered) { workout in
                        NavigationLink { BreezeWorkoutDetail(workout: workout) } label: { row(workout) }
                            .listRowBackground(SoftPalette.surface)
                            .swipeActions {
                                Button(role: .destructive) { delete(workout) } label: { Label("Delete", systemImage: SoftGlyphs.delete) }
                                Button { duplicate(workout) } label: { Label("Duplicate", systemImage: "doc.on.doc") }.tint(SoftPalette.secondary)
                            }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SoftPalette.background)
        .navigationTitle("Workouts")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .modifier(WorkoutSearchModifier(query: $query, isEnabled: !workouts.isEmpty))
        .toolbar {
            if !workouts.isEmpty {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("Sort", selection: $sort) { ForEach(SortOption.allCases) { Text($0.rawValue).tag($0) } }
                    } label: { Image(systemName: "arrow.up.arrow.down") }
                        .accessibilityLabel("Sort Workouts")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: CloudSpacing.md) {
                    if !workouts.isEmpty {
                        NavigationLink { BreezeHistoryList() } label: {
                            Image(systemName: "clock.arrow.circlepath")
                        }
                        .accessibilityLabel("Workout History")
                    }
                    Button { showEditor = true } label: { Image(systemName: SoftGlyphs.add) }
                        .accessibilityLabel("Create Workout")
                }
            }
        }
        .sheet(isPresented: $showEditor, onDismiss: reload) { BreezeWorkoutEditor(workout: nil) }
        .onAppear(perform: reload)
    }

    private func row(_ w: Workout) -> some View {
        VStack(alignment: .leading, spacing: CloudSpacing.xs) {
            Text(w.title).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
            HStack(spacing: CloudSpacing.sm) {
                Label(w.type.displayName, systemImage: w.type.icon)
                Text("\(w.estimatedDurationMinutes) min")
                Text("\(w.exercises.count) ex")
            }
            .font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
            if let last = w.lastPerformedAt {
                Text("Last: \(DateUtils.string(last, DateUtils.shortDay))").font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
            }
        }
    }

    private func filterChip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(AiryTypography.captionMedium)
                .padding(.horizontal, CloudSpacing.sm).padding(.vertical, CloudSpacing.xs)
                .background(isOn ? SoftPalette.primary : SoftPalette.elevatedSurface)
                .foregroundStyle(isOn ? .black : SoftPalette.textSecondary)
                .clipShape(Capsule())
        }
    }

    private func reload() {
        workouts = (try? environment.workoutRepository.fetchWorkouts()) ?? []
    }

    private func delete(_ w: Workout) {
        try? environment.workoutRepository.deleteWorkout(w); reload()
    }

    private func duplicate(_ w: Workout) {
        let copy = Workout(title: w.title + " Copy", workoutDescription: w.workoutDescription, type: w.type, difficulty: w.difficulty, goal: w.goal, estimatedDurationMinutes: w.estimatedDurationMinutes, tags: w.tags, exercises: w.sortedExercises.map {
            WorkoutExercise(name: $0.name, muscleGroup: $0.muscleGroup, equipment: $0.equipment, sets: $0.sets, reps: $0.reps, weightKg: $0.weightKg, durationSeconds: $0.durationSeconds, distanceMeters: $0.distanceMeters, restSeconds: $0.restSeconds, tempo: $0.tempo, rpe: $0.rpe, notes: $0.notes, orderIndex: $0.orderIndex)
        })
        try? environment.workoutRepository.saveWorkout(copy); reload()
    }
}

private struct WorkoutSearchModifier: ViewModifier {
    @Binding var query: String
    let isEnabled: Bool

    func body(content: Content) -> some View {
        if isEnabled {
            content.searchable(text: $query, prompt: "Search Workouts")
        } else {
            content
        }
    }
}
