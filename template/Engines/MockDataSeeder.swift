import Foundation
import SwiftData

enum MockDataSeeder {
    private static let seedVersion = 2
    private static let versionKey = "nimbusMockSeedVersion"

    @MainActor
    static func seedIfNeeded(_ context: ModelContext) {
        #if targetEnvironment(simulator)
        let stored = UserDefaults.standard.integer(forKey: versionKey)
        let existing = (try? context.fetch(FetchDescriptor<UserProfile>())) ?? []
        if stored == seedVersion, !existing.isEmpty { return }
        wipe(context)
        seed(context)
        UserDefaults.standard.set(seedVersion, forKey: versionKey)
        UserDefaults.standard.set(true, forKey: "nimbusReady")
        #endif
    }

    @MainActor
    private static func wipe(_ context: ModelContext) {
        func del<T: PersistentModel>(_ t: T.Type) {
            (try? context.fetch(FetchDescriptor<T>()))?.forEach { context.delete($0) }
        }
        del(WorkoutSession.self); del(Workout.self)
        del(TrainingProgram.self); del(ProgramWeek.self); del(ProgramDay.self)
        del(FoodProduct.self); del(Meal.self); del(MealItem.self); del(HydrationLog.self)
        del(Book.self); del(ReadingSession.self); del(CalendarEvent.self)
        del(BodyMeasurement.self); del(UserGoal.self); del(UserProfile.self)
        try? context.save()
    }

    @MainActor
    private static func seed(_ context: ModelContext) {
        let cal = Calendar.current
        let now = Date()
        func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: -n, to: now) ?? now }
        func at(_ hour: Int, _ date: Date) -> Date { cal.date(byAdding: .hour, value: hour, to: cal.startOfDay(for: date)) ?? date }

        let profile = UserProfile(
            name: "Sofia Lind", age: 29, heightCm: 170, currentWeightKg: 63.5, targetWeightKg: 60,
            activityLevel: "moderate", trainingLevel: .intermediate,
            mainGoals: ["Feel lighter", "Consistent habits", "Read before bed"],
            dailyCaloriesGoal: 2100, proteinGoalGrams: 120, fatGoalGrams: 70, carbsGoalGrams: 230, waterGoalMl: 2800
        )
        context.insert(profile)

        let upper = Workout(title: "Cloud Walk", workoutDescription: "Easy outdoor steps", type: .cardio, difficulty: .intermediate, goal: "Wellness", estimatedDurationMinutes: 35, tags: ["cardio"], exercises: [
            WorkoutExercise(name: "Steady Walk", muscleGroup: .legs, sets: 1, durationSeconds: 2100, restSeconds: 60, orderIndex: 0)
        ])
        let legs = Workout(title: "Gentle Strength", workoutDescription: "Light full-body tone", type: .strength, difficulty: .advanced, goal: "Tone", estimatedDurationMinutes: 40, tags: ["strength"], exercises: [
            WorkoutExercise(name: "Goblet Squat", muscleGroup: .legs, equipment: "Kettlebell", sets: 3, reps: 12, weightKg: 16, restSeconds: 90, orderIndex: 0),
            WorkoutExercise(name: "Push-Up", muscleGroup: .chest, equipment: "Bodyweight", sets: 3, reps: 10, restSeconds: 90, orderIndex: 1),
            WorkoutExercise(name: "Band Row", muscleGroup: .back, equipment: "Band", sets: 3, reps: 15, restSeconds: 90, orderIndex: 2)
        ])
        let hiit = Workout(title: "Pilates Cloud", workoutDescription: "Core & posture", type: .functional, difficulty: .intermediate, goal: "Core", estimatedDurationMinutes: 30, tags: ["functional"], exercises: [
            WorkoutExercise(name: "Dead Bug", muscleGroup: .core, equipment: "Mat", sets: 3, reps: 12, restSeconds: 90, orderIndex: 0),
            WorkoutExercise(name: "Glute Bridge", muscleGroup: .glutes, equipment: "Mat", sets: 3, reps: 15, restSeconds: 90, orderIndex: 1)
        ])
        let mobility = Workout(title: "Stretch & Rest", workoutDescription: "Recovery day", type: .mobility, difficulty: .beginner, goal: "Recovery", estimatedDurationMinutes: 25, tags: ["mobility"], exercises: [
            WorkoutExercise(name: "Figure Four", muscleGroup: .mobility, equipment: "Mat", sets: 2, durationSeconds: 60, restSeconds: 60, orderIndex: 0),
            WorkoutExercise(name: "Neck Release", muscleGroup: .mobility, equipment: "Mat", sets: 2, durationSeconds: 45, restSeconds: 60, orderIndex: 1)
        ])
        [upper, legs, hiit, mobility].forEach { context.insert($0) }
        upper.lastPerformedAt = day(2)
        legs.lastPerformedAt = day(4)
        hiit.lastPerformedAt = day(6)

        func session(_ workout: Workout, daysAgo n: Int, durationMin: Int, volume: Double, rpe: Int) -> WorkoutSession {
            let s = WorkoutSession(workoutId: workout.id, workoutTitle: workout.title, startedAt: at(9, day(n)))
            s.status = .completed
            s.durationSeconds = durationMin * 60
            s.endedAt = cal.date(byAdding: .minute, value: durationMin, to: s.startedAt)
            s.perceivedDifficulty = rpe
            s.mood = ["Strong", "Focused", "Calm", "Energized"].randomElement()
            s.totalVolume = volume
            var sets: [PerformedSet] = []
            for ex in workout.sortedExercises {
                for setIdx in 0..<ex.sets {
                    sets.append(PerformedSet(exerciseName: ex.name, muscleGroup: ex.muscleGroup, setIndex: setIdx, reps: ex.reps, weightKg: ex.weightKg, durationSeconds: ex.durationSeconds, rpe: ex.rpe, isCompleted: true, completedAt: s.startedAt))
                }
            }
            s.performedSets = sets
            s.completedExercisesCount = workout.exercises.count
            s.completedSetsCount = sets.count
            return s
        }

        [session(upper, daysAgo: 14, durationMin: 55, volume: 4200, rpe: 7),
         session(legs, daysAgo: 11, durationMin: 62, volume: 7100, rpe: 8),
         session(hiit, daysAgo: 8, durationMin: 28, volume: 1800, rpe: 6),
         session(upper, daysAgo: 5, durationMin: 58, volume: 4500, rpe: 8),
         session(legs, daysAgo: 2, durationMin: 65, volume: 7400, rpe: 8)
        ].forEach { context.insert($0) }

        let plannedToday = WorkoutSession(workoutId: legs.id, workoutTitle: legs.title, startedAt: at(18, now))
        plannedToday.status = .planned
        context.insert(plannedToday)

        let program = TrainingProgram(
            title: "Soft Start — 6 Weeks",
            programDescription: "Gentle progression at your pace",
            goal: "Feel lighter", difficulty: .intermediate,
            startDate: day(14), endDate: cal.date(byAdding: .day, value: 56, to: now),
            weeksCount: 4, daysPerWeek: 3, status: .active,
            weeks: (1...4).map { w in
                ProgramWeek(weekIndex: w, title: "Week \(w)", notes: w == 1 ? "Foundation" : nil, days: [
                    ProgramDay(dayIndex: 1, weekday: 2, title: "Cloud Walk", plannedWorkoutId: upper.id, isCompleted: w == 1),
                    ProgramDay(dayIndex: 2, weekday: 4, title: "Gentle Strength", plannedWorkoutId: legs.id, isCompleted: w == 1),
                    ProgramDay(dayIndex: 3, weekday: 6, title: "Pilates Cloud", plannedWorkoutId: hiit.id, isCompleted: false)
                ])
            }
        )
        context.insert(program)

        func product(_ name: String, _ brand: String?, _ kcal: Double, _ p: Double, _ f: Double, _ c: Double, fav: Bool = false) -> FoodProduct {
            FoodProduct(source: .manual, name: name, brand: brand, caloriesPer100g: kcal, proteinPer100g: p, fatPer100g: f, carbsPer100g: c, nutriScore: nil, isFavorite: fav)
        }
        let chicken = product("Cottage Cheese", "CloudFarm", 98, 11, 4, 3, fav: true)
        let oats = product("Raspberries", nil, 52, 1.2, 0.7, 12, fav: true)
        let banana = product("Whole Grain Bread", nil, 247, 13, 3.4, 41, fav: true)
        let yogurt = product("Hummus", nil, 166, 8, 10, 14, fav: false)
        let almonds = product("Spinach", nil, 23, 2.9, 0.4, 3.6, fav: false)
        let rice = product("Cod Fillet", nil, 82, 18, 0.7, 0, fav: false)
        let salmon = product("Dark Chocolate", "70%", 598, 7.8, 43, 46, fav: false)
        [chicken, oats, banana, yogurt, almonds, rice, salmon].forEach { context.insert($0) }

        func item(_ p: FoodProduct, _ grams: Double) -> MealItem {
            let r = grams / 100
            return MealItem(foodProductId: p.id, productName: p.name, amountGrams: grams, calories: p.caloriesPer100g * r, protein: p.proteinPer100g * r, fat: p.fatPer100g * r, carbs: p.carbsPer100g * r)
        }
        func meal(_ date: Date, _ type: MealType, _ title: String, _ items: [MealItem]) -> Meal {
            Meal(date: date, type: type, title: title, items: items)
        }
        [
            meal(now, .breakfast, "Berry Parfait", [item(oats, 80), item(banana, 120), item(yogurt, 150)]),
            meal(now, .lunch, "Avocado Toast", [item(chicken, 180), item(rice, 200)]),
            meal(now, .dinner, "Cod & Greens", [item(salmon, 160), item(almonds, 30)])
        ].forEach { context.insert($0) }

        for n in 1...7 {
            let d = day(n)
            [meal(d, .breakfast, "Breakfast", [item(oats, 70), item(yogurt, 150)]),
             meal(d, .lunch, "Lunch", [item(chicken, 150), item(rice, 180)]),
             meal(d, .dinner, "Dinner", [item(salmon, 150)])].forEach { context.insert($0) }
        }

        for ml in [300, 500, 400, 500] { context.insert(HydrationLog(date: now, amountMl: ml)) }
        for n in 1...5 { context.insert(HydrationLog(date: day(n), amountMl: 2800 - 400 + n * 100)) }

        let b1 = Book(title: "The Little Book of Hygge", authors: ["Meik Wiking"], firstPublishYear: 2018, subjects: ["Fitness"], readingStatus: .reading, rating: 5, progressPercent: 0.7, notes: "On my path.")
        let b2 = Book(title: "Ikigai", authors: ["Hector Garcia"], firstPublishYear: 2017, subjects: ["Fitness"], readingStatus: .reading, rating: 4, progressPercent: 0.4, notes: "On my path.")
        let b3 = Book(title: "Big Magic", authors: ["Elizabeth Gilbert"], firstPublishYear: 2016, subjects: ["Fitness"], readingStatus: .completed, rating: 5, progressPercent: 1.0)
        let b4 = Book(title: "Wintering", authors: ["Katherine May"], firstPublishYear: 2015, subjects: ["Fitness"], readingStatus: .wantToRead, rating: 4, progressPercent: 0.0)
        let b5 = Book(title: "More to Explore", authors: ["Various"], firstPublishYear: 2020, subjects: ["Health"], readingStatus: .wantToRead)
        let b6 = Book(title: "Paused Read", authors: ["Various"], firstPublishYear: 2019, subjects: ["Wellness"], readingStatus: .paused, progressPercent: 0.1)
        [b1, b2, b3, b4, b5, b6].forEach { context.insert($0) }
        for n in 0...4 {
            context.insert(ReadingSession(bookId: b1.id, bookTitle: b1.title, date: day(n), durationMinutes: 18 + n * 2, pagesRead: 12 + n))
        }

        func event(_ title: String, _ type: CalendarEventType, _ date: Date, _ status: CalendarEventStatus = .planned) -> CalendarEvent {
            CalendarEvent(title: title, eventType: type, startDate: date, status: status)
        }
        [
            event("Cloud Walk", .workout, at(9, now)),
            event("Meal prep Sunday", .rest, at(14, now)),
            event("Evening reading", .note, at(19, now), .completed),
            event("Cloud Walk", .workout, day(3), .completed),
            event("Gentle Strength", .workout, day(5), .completed)
        ].forEach { context.insert($0) }

        let weights: [Double] = [65.0, 64.5, 64.2, 63.9, 63.7, 63.5, 63.5, 63.5]
        for i in 0..<weights.count {
            let d = cal.date(byAdding: .day, value: -(7 * (weights.count - 1 - i)), to: now) ?? now
            context.insert(BodyMeasurement(date: d, weightKg: weights[i], bodyFatPercent: 18.0 - Double(i) * 0.3, muscleMassKg: 34.0 + Double(i) * 0.2, waistCm: 88 - Double(i) * 0.5, note: i == weights.count - 1 ? "On track." : nil))
        }

        [
            UserGoal(title: "Reach 60 kg", type: .bodyWeight, targetValue: 60, currentValue: 63.5, unit: "kg"),
            UserGoal(title: "10k steps daily", type: .custom, targetValue: 10000, currentValue: 7200, unit: "units"),
            UserGoal(title: "4 gentle sessions", type: .workoutsCount, targetValue: 4, currentValue: 3, unit: "units"),
            UserGoal(title: "Read 20 min", type: .reading, targetValue: 20, currentValue: 12, unit: "units")
        ].forEach { context.insert($0) }

        try? context.save()
    }
}
