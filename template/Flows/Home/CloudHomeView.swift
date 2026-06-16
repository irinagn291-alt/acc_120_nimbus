import SwiftUI

struct CloudHomeView: View {
    @EnvironmentObject private var environment: NimbusContext
    @EnvironmentObject private var network: NetworkMonitor
    @State private var summary: TodayDashboardSummary?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CloudSpacing.md) {
                if !network.isConnected { DriftBanner() }
                if let summary {
                    Text("GENTLE PROGRESS").font(AiryTypography.captionMedium).foregroundStyle(SoftPalette.primary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: CloudSpacing.sm) {
                        NavigationLink { BreezeWorkoutList() } label: {
                            Text("Train Soft").font(AiryTypography.captionMedium)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(SoftPalette.surface)
                                .clipShape(Capsule())
                        }
                        NavigationLink { DriftProgramList() } label: {
                            Text("Your Plan").font(AiryTypography.captionMedium)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(SoftPalette.surface)
                                .clipShape(Capsule())
                        }
                        NavigationLink { FeastDayView() } label: {
                            Text("Today's Feast").font(AiryTypography.captionMedium)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(SoftPalette.surface)
                                .clipShape(Capsule())
                        }
                        NavigationLink { GlowBodyView() } label: {
                            Text("Glow Body").font(AiryTypography.captionMedium)
                                .padding(.horizontal, 14).padding(.vertical, 8)
                                .background(SoftPalette.surface)
                                .clipShape(Capsule())
                        }
                        }
                    }
                    VStack(spacing: CloudSpacing.sm) {
                NavigationLink { BreezeWorkoutList() } label: {
                    softCard("Train Soft", summary.plannedWorkoutTitle ?? "Ready")
                }
                NavigationLink { DriftProgramList() } label: {
                    softCard("Your Plan", "Open programs")
                }
                NavigationLink { FeastDayView() } label: {
                    softCard("Today's Feast", "\(NumberFormatterUtils.int(summary.caloriesConsumed)) / \(NumberFormatterUtils.int(summary.caloriesGoal)) kcal")
                }
                NavigationLink { GlowBodyView() } label: {
                    softCard("Glow Body", "Track measurements")
                }
                NavigationLink { PagesShelfView() } label: {
                    softCard("Pages", summary.currentReadingBookTitle ?? "Shelf")
                }
                NavigationLink { DreamGoalsView() } label: {
                    softCard("Dreams", "\(summary.activeGoalsCount) active")
                }
                    }
                } else {
                    LoadingStateView()
                }
            }
            .padding(CloudSpacing.md)
        }
        .scrollContentBackground(.hidden)
        .background(SoftPalette.background)
        .navigationTitle("Nimbus")
        .toolbarBackground(SoftPalette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { secondaryMenu }
        }
        .onAppear(perform: reload)
    }

    private var secondaryMenu: some View {
        Menu {
            NavigationLink { SkyCalendarView() } label: { Label("Calendar", systemImage: SoftGlyphs.calendar) }
            NavigationLink { SkyAnalyticsView() } label: { Label("Analytics", systemImage: SoftGlyphs.analytics) }
            NavigationLink { GlowBodyView() } label: { Label("Body", systemImage: SoftGlyphs.body) }
            NavigationLink { DreamGoalsView() } label: { Label("Goals", systemImage: SoftGlyphs.goals) }
            NavigationLink { NimbusSettingsView() } label: { Label("Settings", systemImage: SoftGlyphs.settings) }
        } label: {
            Image(systemName: "ellipsis.circle")
        }
    }

    private func reload() {
        summary = try? environment.analyticsService.todaySummary(profile: environment.currentProfile())
    }

    private func softCard(_ title: String, _ subtitle: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(AiryTypography.title3).foregroundStyle(SoftPalette.textPrimary)
                Text(subtitle).font(AiryTypography.caption).foregroundStyle(SoftPalette.textSecondary)
            }
            Spacer()
            Image(systemName: "arrow.right.circle").foregroundStyle(SoftPalette.primary)
        }
        .padding(CloudSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SoftPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: PillRadius.lg))
    }
}
