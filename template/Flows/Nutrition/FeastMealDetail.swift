import SwiftUI

struct FeastMealDetail: View {
    @EnvironmentObject private var environment: NimbusContext
    @Environment(\.dismiss) private var dismiss
    let meal: Meal
    @State private var showAddFood = false
    @State private var refresh = UUID()

    var body: some View {
        ScrollView {
            VStack(spacing: CloudSpacing.md) {
                PuffCard {
                    HStack {
                        summaryItem("\(NumberFormatterUtils.int(meal.totalCalories))", "kcal")
                        summaryItem("\(NumberFormatterUtils.int(meal.totalProtein))", "P")
                        summaryItem("\(NumberFormatterUtils.int(meal.totalFat))", "F")
                        summaryItem("\(NumberFormatterUtils.int(meal.totalCarbs))", "C")
                    }
                }
                PuffCard {
                    VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                        SectionHeader(title: "Food Items")
                        if meal.items.isEmpty { Text("No items").foregroundStyle(SoftPalette.textMuted) }
                        ForEach(meal.items) { item in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(item.productName).foregroundStyle(SoftPalette.textPrimary)
                                    Text("\(NumberFormatterUtils.int(item.amountGrams)) g • \(NumberFormatterUtils.int(item.calories)) kcal").font(.caption).foregroundStyle(SoftPalette.textMuted)
                                }
                                Spacer()
                                Button { remove(item) } label: { Image(systemName: SoftGlyphs.delete).foregroundStyle(SoftPalette.danger) }.frame(width: 44, height: 44)
                            }
                        }
                    }
                }
                .id(refresh)
                CloudButton(title: "Add Food", systemImage: SoftGlyphs.add) { showAddFood = true }
                Button(role: .destructive) { try? environment.nutritionRepository.deleteMeal(meal); dismiss() } label: {
                    Label("Delete Meal", systemImage: SoftGlyphs.delete).frame(maxWidth: .infinity).frame(minHeight: 44)
                }.foregroundStyle(SoftPalette.danger)
            }
            .padding(CloudSpacing.md)
        }
        .background(SoftPalette.background)
        .navigationTitle(meal.type.displayName)
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddFood, onDismiss: { refresh = UUID() }) { FeastAddFlow(date: meal.date) }
    }

    private func summaryItem(_ v: String, _ l: String) -> some View {
        VStack { Text(v).font(AiryTypography.title3).foregroundStyle(SoftPalette.textPrimary); Text(l).font(.caption).foregroundStyle(SoftPalette.textMuted) }.frame(maxWidth: .infinity)
    }

    private func remove(_ item: MealItem) {
        meal.items.removeAll { $0.id == item.id }
        try? environment.nutritionRepository.saveMeal(meal)
        refresh = UUID()
    }
}
