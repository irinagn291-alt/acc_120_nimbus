import SwiftUI

struct NimbusRootView: View {
    @AppStorage("nimbusReady") private var onboardingDone = false
    var body: some View {
        Group { onboardingDone ? AnyView(NimbusTabShell()) : AnyView(NimbusGuideFlow()) }
    }
}

struct NimbusTabShell: View {
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            tabContent.frame(maxWidth: .infinity, maxHeight: .infinity)
            customTabBar
        }
        .background(SoftPalette.background.ignoresSafeArea())
    }

    @ViewBuilder
    private var tabContent: some View {
        switch tab {
        case 0: appNav { CloudHomeView() }
        case 1: appNav { BreezeWorkoutList() }
        case 2: appNav { DriftProgramList() }
        case 3: appNav { FeastDayView() }
        default: appNav { PagesShelfView() }
        }
    }

    private func appNav<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        NavigationStack {
            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(SoftPalette.background)
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(SoftPalette.background, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbarColorScheme(.light, for: .navigationBar)
        }
    }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(0..<5, id: \.self) { i in
                Button { tab = i } label: {
                    VStack(spacing: 4) {
                        Image(systemName: icons[i]).font(.system(size: 20, weight: .semibold))
                        Text(labels[i]).font(.caption2)
                    }
                    .foregroundStyle(tab == i ? SoftPalette.primary : SoftPalette.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
            }
        }
        .background(SoftPalette.surface)
    }

    private let labels = ["Home", "Train", "Plans", "Eat", "Read"]
    private let icons = [SoftGlyphs.today, SoftGlyphs.workouts, SoftGlyphs.programs, SoftGlyphs.nutrition, SoftGlyphs.library]

}

