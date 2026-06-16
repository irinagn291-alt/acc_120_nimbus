import SwiftUI
import Charts

struct SkyAnalyticsView: View {
    @EnvironmentObject private var environment: NimbusContext
    enum Tab: String, CaseIterable, Identifiable {
        case overview = "All", workouts = "Train", nutrition = "Eat", body = "Glow", goals = "Dreams", reading = "Pages"
        var id: String { rawValue }
    }
    @State private var tab: Tab = .overview
    @State private var period: AnalyticsPeriod = .month

    var body: some View {
        ScrollView {
            VStack(spacing: CloudSpacing.md) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: CloudSpacing.sm) {
                        ForEach(AnalyticsPeriod.allCases) { p in
                            Button { period = p } label: {
                                Text(p.displayName).font(AiryTypography.captionMedium)
                                    .padding(.horizontal, 12).padding(.vertical, 6)
                                    .background(period == p ? SoftPalette.primary : SoftPalette.surface)
                                    .foregroundStyle(period == p ? SoftPalette.onPrimary : SoftPalette.textSecondary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: CloudSpacing.sm) {
                    ForEach(Tab.allCases) { item in
                        Button { tab = item } label: {
                            Text(item.rawValue).font(AiryTypography.captionMedium)
                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                                .background(tab == item ? SoftPalette.primary.opacity(0.15) : SoftPalette.surface)
                                .foregroundStyle(tab == item ? SoftPalette.primary : SoftPalette.textSecondary)
                                .clipShape(RoundedRectangle(cornerRadius: PillRadius.md))
                        }
                    }
                }
                tabBody
            }
            .padding(CloudSpacing.md)
        }
        .background(SoftPalette.background)
        .navigationTitle("Sky Insights")
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private func metricWrap<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        VStack(spacing: CloudSpacing.sm, content: content)
    }

    private func chartBlock<C: View>(_ title: String, @ViewBuilder _ chart: () -> C) -> some View {
        VStack(alignment: .leading, spacing: CloudSpacing.sm) {
            Text(title).font(AiryTypography.title3).foregroundStyle(SoftPalette.textPrimary)
            chart().frame(height: 170).padding(CloudSpacing.md)
                .background(SoftPalette.surface).clipShape(RoundedRectangle(cornerRadius: PillRadius.lg))
        }
    }

    private var overview: some View {
        let w = (try? environment.analyticsService.workoutSummary(period: period))
        let g = (try? environment.analyticsService.goalSummary())
        let r = (try? environment.analyticsService.readingSummary(period: period))
        let b = (try? environment.analyticsService.bodySummary(period: period))
        return metricWrap {
            FloatMetric(title: "Workouts", value: "\(w?.sessionsCount ?? 0)", color: SoftPalette.primary, icon: SoftGlyphs.workouts)
            FloatMetric(title: "Training Time", value: NumberFormatterUtils.durationMinutes(w?.totalDurationMinutes ?? 0), color: SoftPalette.secondary, icon: "clock.fill")
            FloatMetric(title: "Volume", value: NumberFormatterUtils.int(w?.totalVolume ?? 0), color: SoftPalette.info, icon: "scalemass")
            FloatMetric(title: "Goals Done", value: "\(g?.completedGoalsCount ?? 0)", color: SoftPalette.success, icon: SoftGlyphs.goals)
            FloatMetric(title: "Books Done", value: "\(r?.completedBooksCount ?? 0)", color: SoftPalette.accent, icon: SoftGlyphs.library)
            FloatMetric(title: "Weight", value: b?.currentWeightKg.map { "\(NumberFormatterUtils.decimal($0)) kg" } ?? "—", color: SoftPalette.warning, icon: SoftGlyphs.body)
        }
    }

    private var workouts: some View {
        let summary = try? environment.analyticsService.workoutSummary(period: period)
        let perDay = (try? environment.analyticsService.workoutsPerDay(period: period)) ?? []
        let volume = (try? environment.analyticsService.volumePoints(period: period)) ?? []
        return VStack(spacing: CloudSpacing.md) {
            if let summary, summary.sessionsCount == 0 {
                MistyEmptyView(systemImage: SoftGlyphs.workouts, title: "No data yet", message: "Complete workouts to unlock stats.")
            } else {
                metricWrap {
                    FloatMetric(title: "Sessions", value: "\(summary?.sessionsCount ?? 0)", color: SoftPalette.primary, icon: SoftGlyphs.workouts)
                    FloatMetric(title: "Avg Duration", value: "\(Int(summary?.averageDurationMinutes ?? 0)) min", color: SoftPalette.secondary, icon: "clock")
                    FloatMetric(title: "Completion", value: "\(Int((summary?.completionRate ?? 0) * 100))%", color: SoftPalette.success, icon: "checkmark")
                    FloatMetric(title: "Avg RPE", value: summary?.averageRPE.map { NumberFormatterUtils.decimal($0) } ?? "—", color: SoftPalette.accent, icon: "gauge")
                }
                chartBlock("Workouts per Week") {
                    Chart(perDay) { BarMark(x: .value("Date", $0.date, unit: .day), y: .value("Count", $0.count)).foregroundStyle(SoftPalette.primary) }
                }
                chartBlock("Training Volume") {
                    Chart(volume) { LineMark(x: .value("Date", $0.date), y: .value("Volume", $0.volume)).foregroundStyle(SoftPalette.info) }
                }
            }
        }
    }

    private var nutrition: some View {
        let goal = environment.currentProfile()?.dailyCaloriesGoal ?? 2200
        let summary = try? environment.analyticsService.nutritionSummary(period: period, caloriesGoal: goal)
        let points = (try? environment.analyticsService.caloriesPoints(period: period, goal: goal)) ?? []
        return VStack(spacing: CloudSpacing.md) {
            if points.isEmpty {
                MistyEmptyView(systemImage: SoftGlyphs.nutrition, title: "No data yet", message: "Log meals to see nutrition trends.")
            } else {
                metricWrap {
                    FloatMetric(title: "Avg Calories", value: NumberFormatterUtils.int(summary?.averageCalories ?? 0), color: SoftPalette.accent, icon: SoftGlyphs.calories)
                    FloatMetric(title: "Avg Protein", value: "\(NumberFormatterUtils.int(summary?.averageProtein ?? 0)) g", color: SoftPalette.protein, icon: SoftGlyphs.protein)
                    FloatMetric(title: "Avg Fat", value: "\(NumberFormatterUtils.int(summary?.averageFat ?? 0)) g", color: SoftPalette.fat, icon: SoftGlyphs.fat)
                    FloatMetric(title: "Target Hit", value: "\(Int((summary?.targetHitRate ?? 0) * 100))%", color: SoftPalette.success, icon: "target")
                }
                chartBlock("Calories vs Goal") {
                    Chart(points) {
                        BarMark(x: .value("Date", $0.date, unit: .day), y: .value("Calories", $0.calories)).foregroundStyle(SoftPalette.accent)
                        RuleMark(y: .value("Goal", goal)).foregroundStyle(SoftPalette.textMuted).lineStyle(StrokeStyle(dash: [5]))
                    }
                }
            }
        }
    }

    private var bodyTab: some View {
        let summary = try? environment.analyticsService.bodySummary(period: period)
        let points = (try? environment.analyticsService.weightPoints(period: period)) ?? []
        return VStack(spacing: CloudSpacing.md) {
            metricWrap {
                FloatMetric(title: "Current Weight", value: summary?.currentWeightKg.map { "\(NumberFormatterUtils.decimal($0)) kg" } ?? "—", color: SoftPalette.primary, icon: SoftGlyphs.body)
                FloatMetric(title: "Weight Change", value: summary?.weightChangeKg.map { "\(NumberFormatterUtils.decimal($0)) kg" } ?? "—", color: SoftPalette.secondary, icon: "arrow.up.arrow.down")
            }
            if points.count >= 2 {
                chartBlock("Weight Trend") {
                    Chart(points) { LineMark(x: .value("Date", $0.date), y: .value("Weight", $0.weightKg)).foregroundStyle(SoftPalette.primary) }
                }
            } else {
                MistyEmptyView(systemImage: SoftGlyphs.body, title: "No data yet", message: "Add body measurements to see trends.")
            }
        }
    }

    private var goals: some View {
        let summary = try? environment.analyticsService.goalSummary()
        return metricWrap {
            FloatMetric(title: "Active", value: "\(summary?.activeGoalsCount ?? 0)", color: SoftPalette.primary, icon: SoftGlyphs.goals)
            FloatMetric(title: "Completed", value: "\(summary?.completedGoalsCount ?? 0)", color: SoftPalette.success, icon: "checkmark.circle")
            FloatMetric(title: "Overdue", value: "\(summary?.overdueGoalsCount ?? 0)", color: SoftPalette.danger, icon: "exclamationmark")
            FloatMetric(title: "Avg Progress", value: "\(Int((summary?.averageProgress ?? 0) * 100))%", color: SoftPalette.secondary, icon: "chart.bar")
        }
    }

    private var reading: some View {
        let summary = try? environment.analyticsService.readingSummary(period: period)
        return metricWrap {
            FloatMetric(title: "Saved Books", value: "\(summary?.savedBooksCount ?? 0)", color: SoftPalette.primary, icon: SoftGlyphs.library)
            FloatMetric(title: "Reading", value: "\(summary?.currentlyReadingCount ?? 0)", color: SoftPalette.secondary, icon: "book")
            FloatMetric(title: "Completed", value: "\(summary?.completedBooksCount ?? 0)", color: SoftPalette.success, icon: "checkmark.circle")
            FloatMetric(title: "Reading Time", value: NumberFormatterUtils.durationMinutes(summary?.totalReadingMinutes ?? 0), color: SoftPalette.accent, icon: "clock")
        }
    }

    @ViewBuilder private var tabBody: some View {
        switch tab {
        case .overview: overview
        case .workouts: workouts
        case .nutrition: nutrition
        case .body: bodyTab
        case .goals: goals
        case .reading: reading
        }
    }

}
