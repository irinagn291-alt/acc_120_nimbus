import SwiftUI

struct NimbusGuideFlow: View {
    @EnvironmentObject private var environment: NimbusContext
    @AppStorage("nimbusReady") private var onboardingDone = false
    @State private var step = 0
    @State private var selectedGoals: Set<String> = []
    @State private var trainingLevel: DifficultyLevel = .beginner
    @State private var age = ""
    @State private var height = ""
    @State private var currentWeight = ""
    @State private var targetWeight = ""
    @State private var activityLevel = "Moderate"
    @State private var calories = "2200"
    @State private var protein = "140"
    @State private var fat = "70"
    @State private var carbs = "250"
    @State private var water = "2500"
    private let goalOptions = ["Feel stronger", "Feel lighter", "Stay consistent", "Get toned", "Run further", "Stretch daily", "Eat mindfully", "Read more"]

    var body: some View {
        ZStack {
            SoftPalette.background.ignoresSafeArea()
            VStack(spacing: 0) {
                ProgressView(value: Double(step + 1), total: Double(6))
                    .tint(SoftPalette.primary)
                    .padding()
                TabView(selection: $step) {
                                        welcome.tag(0)
                    goals.tag(1)
                    level.tag(2)
                    bodyProfile.tag(3)
                    nutrition.tag(4)
                    finish.tag(5)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: step)
            }
        }
    }

    private func container<Content: View>(title: String, subtitle: String? = nil, @ViewBuilder content: () -> Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CloudSpacing.lg) {
                VStack(alignment: .leading, spacing: CloudSpacing.xs) {
                    Text(title).font(AiryTypography.title1).foregroundStyle(SoftPalette.textPrimary)
                    if let subtitle { Text(subtitle).font(AiryTypography.body).foregroundStyle(SoftPalette.textSecondary) }
                }
                content()
            }
            .padding(CloudSpacing.lg)
        }
    }

    private var welcome: some View {
        VStack {
            Spacer()
            VStack(spacing: CloudSpacing.md) {
                Image(systemName: "SoftGlyphs.today")
                    .font(.system(size: 80))
                    .foregroundStyle(SoftPalette.primary)
                Text("Float into wellness")
                    .font(AiryTypography.title1)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(SoftPalette.textPrimary)
                Text("Nimbus makes fitness feel light — track meals, workouts, and reading without pressure.")
                    .font(AiryTypography.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(SoftPalette.textSecondary)
            }
            .padding(CloudSpacing.lg)
            Spacer()
            CloudButton(title: "Let's drift") { next() }.padding(CloudSpacing.lg)
        }
    }

    private var goals: some View {
        VStack {
            container(title: "Dreams for your body", subtitle: "Select all that feel right.") {
                VStack(spacing: CloudSpacing.sm) {
                    ForEach(goalOptions, id: \.self) { goal in
                        selectableRow(goal, isOn: selectedGoals.contains(goal)) {
                            if selectedGoals.contains(goal) { selectedGoals.remove(goal) } else { selectedGoals.insert(goal) }
                        }
                    }
                }
            }
            CloudButton(title: "Continue") { next() }.padding(CloudSpacing.lg)
        }
    }

    private var level: some View {
        VStack {
            container(title: "Where are you today?") {
                VStack(spacing: CloudSpacing.sm) {
                    ForEach(DifficultyLevel.allCases) { lvl in
                        selectableRow(lvl.displayName, isOn: trainingLevel == lvl) { trainingLevel = lvl }
                    }
                }
            }
            CloudButton(title: "Continue") { next() }.padding(CloudSpacing.lg)
        }
    }

    private var bodyProfile: some View {
        VStack {
            container(title: "A little about you", subtitle: "Just for your personal estimates.") {
                VStack(spacing: CloudSpacing.sm) {
                    field("Age", text: $age, keyboard: .numberPad)
                    field("Height (cm)", text: $height, keyboard: .decimalPad)
                    field("Weight (kg)", text: $currentWeight, keyboard: .decimalPad)
                    field("Target (kg)", text: $targetWeight, keyboard: .decimalPad)
                }
            }
            CloudButton(title: "Continue") { next() }.padding(CloudSpacing.lg)
        }
    }

    private var nutrition: some View {
        VStack {
            container(title: "Daily nourishment", subtitle: "Soft targets you can tweak later.") {
                VStack(spacing: CloudSpacing.sm) {
                    field("Calories", text: $calories, keyboard: .numberPad)
                    field("Protein (g)", text: $protein, keyboard: .numberPad)
                    field("Fat (g)", text: $fat, keyboard: .numberPad)
                    field("Carbs (g)", text: $carbs, keyboard: .numberPad)
                    field("Water (ml)", text: $water, keyboard: .numberPad)
                }
            }
            CloudButton(title: "Continue") { next() }.padding(CloudSpacing.lg)
        }
    }

    private var finish: some View {
        VStack {
            Spacer()
            VStack(spacing: CloudSpacing.md) {
                Image(systemName: SoftGlyphs.success)
                    .font(.system(size: 80))
                    .foregroundStyle(SoftPalette.primary)
                Text("Cloud nine awaits").font(AiryTypography.title1).foregroundStyle(SoftPalette.textPrimary)
                Text("Private, peaceful, always yours.")
                    .font(AiryTypography.body).multilineTextAlignment(.center).foregroundStyle(SoftPalette.textSecondary)
            }
            .padding(CloudSpacing.lg)
            Spacer()
            CloudButton(title: "Open Nimbus") { complete() }.padding(CloudSpacing.lg)
        }
    }

    private func selectableRow(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).foregroundStyle(SoftPalette.textPrimary)
                Spacer()
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isOn ? SoftPalette.primary : SoftPalette.textMuted)
            }
            .padding()
            .frame(minHeight: CloudSize.minTouchTarget)
            .background(isOn ? SoftPalette.primary.opacity(0.12) : SoftPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: PillRadius.md))
        }
    }

    private func field(_ title: String, text: Binding<String>, keyboard: UIKeyboardType) -> some View {
        HStack {
            Text(title).foregroundStyle(SoftPalette.textSecondary)
            Spacer()
            TextField("", text: text)
                .keyboardType(keyboard)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(SoftPalette.textPrimary)
        }
        .padding()
        .background(SoftPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: PillRadius.md))
    }

    private func next() { withAnimation { step = min(step + 1, 4) } }

    private func complete() {
        let profile = UserProfile(
            age: Int(age), heightCm: Double(height), currentWeightKg: Double(currentWeight),
            targetWeightKg: Double(targetWeight), activityLevel: activityLevel.lowercased(),
            trainingLevel: trainingLevel, mainGoals: Array(selectedGoals),
            dailyCaloriesGoal: Double(calories) ?? 2200, proteinGoalGrams: Double(protein) ?? 140,
            fatGoalGrams: Double(fat) ?? 70, carbsGoalGrams: Double(carbs) ?? 250, waterGoalMl: Int(water) ?? 2500
        )
        try? environment.profileRepository.saveProfile(profile)
        HapticsManager.success()
        onboardingDone = true
    }
}
