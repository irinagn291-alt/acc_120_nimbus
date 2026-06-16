import Foundation

enum WorkoutType: String, Codable, CaseIterable, Identifiable {
    case strength, cardio, stretching, functional, mobility, recovery, mixed
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .strength: "Strength"
        case .cardio: "Cardio"
        case .stretching: "Stretching"
        case .functional: "Functional"
        case .mobility: "Mobility"
        case .recovery: "Recovery"
        case .mixed: "Mixed"
        }
    }
    var icon: String {
        switch self {
        case .strength: "figure.strengthtraining.traditional"
        case .cardio: "figure.run"
        case .stretching: "figure.flexibility"
        case .functional: "figure.cross.training"
        case .mobility: "figure.mind.and.body"
        case .recovery: "bed.double.fill"
        case .mixed: "square.grid.2x2.fill"
        }
    }
}

enum DifficultyLevel: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced, professional
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .beginner: "Beginner"
        case .intermediate: "Intermediate"
        case .advanced: "Advanced"
        case .professional: "Professional"
        }
    }
}

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest, back, legs, shoulders, arms, core, glutes, fullBody, cardio, mobility, other
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .chest: "Chest"
        case .back: "Back"
        case .legs: "Legs"
        case .shoulders: "Shoulders"
        case .arms: "Arms"
        case .core: "Core"
        case .glutes: "Glutes"
        case .fullBody: "Full Body"
        case .cardio: "Cardio"
        case .mobility: "Mobility"
        case .other: "Other"
        }
    }
}

enum SessionStatus: String, Codable, CaseIterable, Identifiable {
    case planned, inProgress, completed, skipped, cancelled
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .planned: "Planned"
        case .inProgress: "In Progress"
        case .completed: "Completed"
        case .skipped: "Skipped"
        case .cancelled: "Cancelled"
        }
    }
}

enum ProgramStatus: String, Codable, CaseIterable, Identifiable {
    case draft, active, paused, completed
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .draft: "Draft"
        case .active: "Active"
        case .paused: "Paused"
        case .completed: "Completed"
        }
    }
}

enum FoodSource: String, Codable, CaseIterable, Identifiable {
    case manual, openFoodFacts, imported
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .manual: "Manual"
        case .openFoodFacts: "OpenFoodFacts"
        case .imported: "Imported"
        }
    }
}

enum MealType: String, Codable, CaseIterable, Identifiable {
    case breakfast, snack, lunch, dinner, postWorkout, custom
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .breakfast: "Breakfast"
        case .snack: "Snack"
        case .lunch: "Lunch"
        case .dinner: "Dinner"
        case .postWorkout: "Post Workout"
        case .custom: "Custom"
        }
    }
    var icon: String {
        switch self {
        case .breakfast: "sunrise.fill"
        case .snack: "carrot.fill"
        case .lunch: "sun.max.fill"
        case .dinner: "moon.stars.fill"
        case .postWorkout: "bolt.fill"
        case .custom: "fork.knife"
        }
    }
}

enum ReadingStatus: String, Codable, CaseIterable, Identifiable {
    case wantToRead, reading, completed, paused, abandoned
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .wantToRead: "Want to Read"
        case .reading: "Reading"
        case .completed: "Completed"
        case .paused: "Paused"
        case .abandoned: "Abandoned"
        }
    }
}

enum CalendarEventType: String, Codable, CaseIterable, Identifiable {
    case workout, mealPlan, rest, measurement, reading, competition, note
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .workout: "Workout"
        case .mealPlan: "Meal Plan"
        case .rest: "Rest Day"
        case .measurement: "Body Measurement"
        case .reading: "Reading"
        case .competition: "Competition"
        case .note: "Note"
        }
    }
    var icon: String {
        switch self {
        case .workout: "figure.strengthtraining.traditional"
        case .mealPlan: "fork.knife"
        case .rest: "bed.double.fill"
        case .measurement: "scalemass.fill"
        case .reading: "books.vertical.fill"
        case .competition: "trophy.fill"
        case .note: "note.text"
        }
    }
}

enum CalendarEventStatus: String, Codable, CaseIterable, Identifiable {
    case planned, completed, skipped, moved, cancelled
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .planned: "Planned"
        case .completed: "Completed"
        case .skipped: "Skipped"
        case .moved: "Moved"
        case .cancelled: "Cancelled"
        }
    }
}

enum GoalType: String, Codable, CaseIterable, Identifiable {
    case bodyWeight, calories, protein, workoutsCount, workoutDuration, water, reading, programCompletion, custom
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .bodyWeight: "Body Weight"
        case .calories: "Calories"
        case .protein: "Protein"
        case .workoutsCount: "Workouts Count"
        case .workoutDuration: "Workout Duration"
        case .water: "Water"
        case .reading: "Reading"
        case .programCompletion: "Program Completion"
        case .custom: "Custom"
        }
    }
    var defaultUnit: String {
        switch self {
        case .bodyWeight: "kg"
        case .calories: "kcal"
        case .protein: "g"
        case .workoutsCount: "sessions"
        case .workoutDuration: "min"
        case .water: "ml"
        case .reading: "books"
        case .programCompletion: "%"
        case .custom: ""
        }
    }
}

import Foundation
import SwiftData

@Model
final class Workout {
    var id: UUID
    var title: String
    var workoutDescription: String?
    var type: WorkoutType
    var difficulty: DifficultyLevel
    var goal: String?
    var estimatedDurationMinutes: Int
    var tags: [String]
    var lastPerformedAt: Date?
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade)
    var exercises: [WorkoutExercise]

    init(
        id: UUID = UUID(),
        title: String,
        workoutDescription: String? = nil,
        type: WorkoutType = .strength,
        difficulty: DifficultyLevel = .beginner,
        goal: String? = nil,
        estimatedDurationMinutes: Int = 60,
        tags: [String] = [],
        exercises: [WorkoutExercise] = []
    ) {
        self.id = id
        self.title = title
        self.workoutDescription = workoutDescription
        self.type = type
        self.difficulty = difficulty
        self.goal = goal
        self.estimatedDurationMinutes = estimatedDurationMinutes
        self.tags = tags
        self.exercises = exercises
        self.createdAt = .now
        self.updatedAt = .now
    }

    var sortedExercises: [WorkoutExercise] {
        exercises.sorted { $0.orderIndex < $1.orderIndex }
    }
}

@Model
final class WorkoutExercise {
    var id: UUID
    var name: String
    var muscleGroup: MuscleGroup
    var equipment: String?
    var sets: Int
    var reps: Int?
    var weightKg: Double?
    var durationSeconds: Int?
    var distanceMeters: Double?
    var restSeconds: Int
    var tempo: String?
    var rpe: Int?
    var notes: String?
    var orderIndex: Int

    init(
        id: UUID = UUID(),
        name: String,
        muscleGroup: MuscleGroup = .other,
        equipment: String? = nil,
        sets: Int = 3,
        reps: Int? = nil,
        weightKg: Double? = nil,
        durationSeconds: Int? = nil,
        distanceMeters: Double? = nil,
        restSeconds: Int = 90,
        tempo: String? = nil,
        rpe: Int? = nil,
        notes: String? = nil,
        orderIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.muscleGroup = muscleGroup
        self.equipment = equipment
        self.sets = sets
        self.reps = reps
        self.weightKg = weightKg
        self.durationSeconds = durationSeconds
        self.distanceMeters = distanceMeters
        self.restSeconds = restSeconds
        self.tempo = tempo
        self.rpe = rpe
        self.notes = notes
        self.orderIndex = orderIndex
    }
}

@Model
final class WorkoutSession {
    var id: UUID
    var workoutId: UUID?
    var workoutTitle: String
    var startedAt: Date
    var endedAt: Date?
    var durationSeconds: Int
    var status: SessionStatus
    var perceivedDifficulty: Int?
    var mood: String?
    var notes: String?
    var totalVolume: Double
    var completedExercisesCount: Int
    var completedSetsCount: Int

    @Relationship(deleteRule: .cascade)
    var performedSets: [PerformedSet]

    init(
        id: UUID = UUID(),
        workoutId: UUID? = nil,
        workoutTitle: String,
        startedAt: Date = .now
    ) {
        self.id = id
        self.workoutId = workoutId
        self.workoutTitle = workoutTitle
        self.startedAt = startedAt
        self.durationSeconds = 0
        self.status = .inProgress
        self.totalVolume = 0
        self.completedExercisesCount = 0
        self.completedSetsCount = 0
        self.performedSets = []
    }
}

@Model
final class PerformedSet {
    var id: UUID
    var exerciseName: String
    var muscleGroup: MuscleGroup
    var setIndex: Int
    var reps: Int?
    var weightKg: Double?
    var durationSeconds: Int?
    var distanceMeters: Double?
    var rpe: Int?
    var isCompleted: Bool
    var completedAt: Date?

    init(
        id: UUID = UUID(),
        exerciseName: String,
        muscleGroup: MuscleGroup = .other,
        setIndex: Int,
        reps: Int? = nil,
        weightKg: Double? = nil,
        durationSeconds: Int? = nil,
        distanceMeters: Double? = nil,
        rpe: Int? = nil,
        isCompleted: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.muscleGroup = muscleGroup
        self.setIndex = setIndex
        self.reps = reps
        self.weightKg = weightKg
        self.durationSeconds = durationSeconds
        self.distanceMeters = distanceMeters
        self.rpe = rpe
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }
}
