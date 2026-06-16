import SwiftUI

struct FeastDayView: View {

    @EnvironmentObject private var environment: NimbusContext
    @EnvironmentObject private var network: NetworkMonitor
    @State private var date = Date.now
    @State private var meals: [Meal] = []
    @State private var summary = NutritionSummary.zero
    @State private var waterMl = 0
    @State private var showAddFood = false
    @State private var showWater = false
    private var profile: UserProfile? { environment.currentProfile() }

    private func shift(_ v: Int) { date = Calendar.current.date(byAdding: .day, value: v, to: date) ?? date }
    private func reload() {
        meals = (try? environment.nutritionRepository.fetchMeals(for: date)) ?? []
        summary = environment.nutritionCalculation.summary(for: meals)
        waterMl = ((try? environment.nutritionRepository.fetchHydrationLogs(for: date)) ?? []).reduce(0) { $0 + $1.amountMl }
    }
    private func addWater(_ ml: Int) {
        try? environment.nutritionRepository.addHydration(amountMl: ml, date: date)
        HapticsManager.light(); reload()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: CloudSpacing.md) {
                if !network.isConnected { DriftBanner() }
                dateSelector
                caloriePill
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: CloudSpacing.sm) {
                    macroCard("Protein", summary.protein, SoftPalette.protein)
                    macroCard("Fat", summary.fat, SoftPalette.fat)
                    macroCard("Carbs", summary.carbs, SoftPalette.carbs)
                }
                VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                    Text("💧 \(waterMl) ml").font(AiryTypography.title3).foregroundStyle(SoftPalette.primary)
                    waterControls
                }
                .padding(CloudSpacing.md).background(SoftPalette.surface).clipShape(RoundedRectangle(cornerRadius: PillRadius.lg))
                mealsSection
            }
            .padding(CloudSpacing.md)
        }
        .background(SoftPalette.background)
        .navigationTitle("Today's Feast")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showAddFood = true } label: { Image(systemName: SoftGlyphs.add) } } }
        .sheet(isPresented: $showAddFood, onDismiss: reload) { FeastAddFlow(date: date) }
        .sheet(isPresented: $showWater, onDismiss: reload) { AddWaterSheet(date: date) }
        .onAppear(perform: reload).onChange(of: date) { _, _ in reload() }
    }


    private var dateSelector: some View {
        HStack {
            Button { shift(-1) } label: { Image(systemName: "chevron.left") }
            Spacer()
            Text(DateUtils.string(date, DateUtils.dayMonth)).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
            Spacer()
            Button { shift(1) } label: { Image(systemName: "chevron.right") }
        }
        .padding(.horizontal, CloudSpacing.sm).padding(.vertical, CloudSpacing.xs)
        .background(SoftPalette.surface).clipShape(RoundedRectangle(cornerRadius: PillRadius.md))
    }


    private var waterControls: some View {
        HStack(spacing: CloudSpacing.sm) {
            ForEach([250, 500], id: \.self) { ml in
                Button { addWater(ml) } label: {
                    Text("+\(ml)").font(AiryTypography.captionMedium)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(SoftPalette.primary.opacity(0.15)).foregroundStyle(SoftPalette.primary)
                        .clipShape(Capsule())
                }
            }
            Button { showWater = true } label: {
                Text("Custom").font(AiryTypography.captionMedium)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(SoftPalette.surface).foregroundStyle(SoftPalette.textSecondary)
                    .clipShape(Capsule())
            }
        }
    }


    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: CloudSpacing.sm) {
            Text("Meals").font(AiryTypography.captionMedium).foregroundStyle(SoftPalette.textSecondary)
            if meals.isEmpty {
                MistyEmptyView(systemImage: SoftGlyphs.nutrition, title: "No meals", message: "Add food to start tracking.", actionTitle: "Add") { showAddFood = true }
            } else {
                ForEach(meals) { meal in
                    NavigationLink { FeastMealDetail(meal: meal) } label: { mealRowCloud(meal) }
                }
            }
        }
    }

    private var caloriePill: some View {
        let goal = profile?.dailyCaloriesGoal ?? 2200
        return Text("\(NumberFormatterUtils.int(summary.calories)) / \(NumberFormatterUtils.int(goal)) kcal")
            .font(AiryTypography.title2).foregroundStyle(SoftPalette.onPrimary)
            .frame(maxWidth: .infinity).padding(CloudSpacing.lg)
            .background(SoftPalette.primary).clipShape(RoundedRectangle(cornerRadius: PillRadius.xl))
    }

    private func macroCard(_ n: String, _ v: Double, _ c: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(NumberFormatterUtils.int(v))g").font(AiryTypography.title3).foregroundStyle(c)
            Text(n).font(AiryTypography.caption).foregroundStyle(SoftPalette.textSecondary)
        }
        .frame(maxWidth: .infinity).padding(CloudSpacing.md)
        .background(SoftPalette.surface).clipShape(RoundedRectangle(cornerRadius: PillRadius.md))
    }

    private func mealRowCloud(_ meal: Meal) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meal.type.displayName).font(AiryTypography.bodyMedium).foregroundStyle(SoftPalette.textPrimary)
            Text("\(NumberFormatterUtils.int(meal.totalCalories)) kcal · \(meal.items.count) items").font(AiryTypography.caption).foregroundStyle(SoftPalette.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(CloudSpacing.md)
        .background(SoftPalette.surface).clipShape(RoundedRectangle(cornerRadius: PillRadius.lg))
    }
}


struct AddWaterSheet: View {
    @EnvironmentObject private var environment: NimbusContext
    @Environment(\.dismiss) private var dismiss
    var date: Date = .now
    @State private var amount = "250"
    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") { TextField("ml", text: $amount).keyboardType(.numberPad) }
            }
            .navigationTitle("Add Water")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(SoftPalette.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if let ml = Int(amount), ml > 0, ml <= 5000 {
                            try? environment.nutritionRepository.addHydration(amountMl: ml, date: date)
                            HapticsManager.success()
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}
