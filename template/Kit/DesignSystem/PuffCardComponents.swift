import SwiftUI

struct PuffCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(CloudSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SoftPalette.surface)
            .clipShape(RoundedRectangle(cornerRadius: PillRadius.lg, style: .continuous))
    }
}

struct CloudButton: View {
    let title: String
    var systemImage: String? = nil
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            guard !isLoading else { return }
            action()
        } label: {
            HStack(spacing: CloudSpacing.xs) {
                if isLoading {
                    ProgressView().tint(SoftPalette.onPrimary)
                } else if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title).font(.headline)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
            .foregroundStyle(SoftPalette.onPrimary)
            .background(SoftPalette.primary)
            .clipShape(RoundedRectangle(cornerRadius: PillRadius.md, style: .continuous))
        }
        .disabled(isLoading)
        .accessibilityLabel(title)
    }
}

struct MistButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: CloudSpacing.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title).font(.headline)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
            .foregroundStyle(SoftPalette.textPrimary)
            .background(SoftPalette.elevatedSurface)
            .clipShape(RoundedRectangle(cornerRadius: PillRadius.md, style: .continuous))
        }
        .accessibilityLabel(title)
    }
}

struct FloatMetric: View {
    let title: String
    let value: String
    var subtitle: String? = nil
    let color: Color
    let icon: String

    var body: some View {
        PuffCard {
            VStack(alignment: .leading, spacing: CloudSpacing.sm) {
                HStack(spacing: CloudSpacing.xs) {
                    Image(systemName: icon).foregroundStyle(color)
                    Text(title)
                        .font(AiryTypography.captionMedium)
                        .foregroundStyle(SoftPalette.textSecondary)
                    Spacer()
                }
                Text(value)
                    .font(AiryTypography.metric)
                    .foregroundStyle(SoftPalette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if let subtitle {
                    Text(subtitle)
                        .font(AiryTypography.caption)
                        .foregroundStyle(SoftPalette.textMuted)
                }
            }
        }
    }
}

struct MistyEmptyView: View {
    let systemImage: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: CloudSpacing.md) {
            Spacer(minLength: CloudSpacing.lg)
            Image(systemName: systemImage)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(SoftPalette.textMuted)
            Text(title)
                .font(AiryTypography.title3)
                .foregroundStyle(SoftPalette.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(AiryTypography.body)
                .foregroundStyle(SoftPalette.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                CloudButton(title: actionTitle, systemImage: "plus", action: action)
                    .padding(.top, CloudSpacing.xs)
            }
            Spacer(minLength: CloudSpacing.lg)
        }
        .padding(.horizontal, CloudSpacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SoftPalette.background)
    }
}

struct ErrorStateView: View {
    let title: String
    let message: String
    var retryTitle: String? = nil
    var retryAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: CloudSpacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 42, weight: .semibold))
                .foregroundStyle(SoftPalette.warning)
            Text(title)
                .font(AiryTypography.title3)
                .foregroundStyle(SoftPalette.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(AiryTypography.body)
                .foregroundStyle(SoftPalette.textSecondary)
                .multilineTextAlignment(.center)
            if let retryTitle, let retryAction {
                MistButton(title: retryTitle, systemImage: "arrow.clockwise", action: retryAction)
            }
        }
        .padding(CloudSpacing.lg)
        .frame(maxWidth: .infinity)
    }
}

struct LoadingStateView: View {
    var message: String = "Loading..."
    var body: some View {
        VStack(spacing: CloudSpacing.md) {
            ProgressView().tint(SoftPalette.primary)
            Text(message)
                .font(AiryTypography.body)
                .foregroundStyle(SoftPalette.textSecondary)
        }
        .padding(CloudSpacing.lg)
        .frame(maxWidth: .infinity)
    }
}

struct DriftBanner: View {
    var body: some View {
        HStack(spacing: CloudSpacing.sm) {
            Image(systemName: "wifi.slash").foregroundStyle(SoftPalette.warning)
            Text("No Internet Connection. Saved data is still available.")
                .font(AiryTypography.captionMedium)
                .foregroundStyle(SoftPalette.textPrimary)
            Spacer()
        }
        .padding(CloudSpacing.sm)
        .background(SoftPalette.warning.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: PillRadius.md, style: .continuous))
        .accessibilityLabel("No Internet Connection. Saved data is still available.")
    }
}

struct HaloRing: View {
    let progress: Double
    var lineWidth: CGFloat = 10
    var color: Color = SoftPalette.primary

    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.18), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}

struct MacroLegend: View {
    let protein: Double
    let fat: Double
    let carbs: Double

    var body: some View {
        HStack(spacing: CloudSpacing.md) {
            legendItem(title: "Protein", value: protein, color: SoftPalette.protein)
            legendItem(title: "Fat", value: fat, color: SoftPalette.fat)
            legendItem(title: "Carbs", value: carbs, color: SoftPalette.carbs)
        }
    }

    private func legendItem(title: String, value: Double, color: Color) -> some View {
        HStack(spacing: CloudSpacing.xs) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text("\(title) \(Int(value)) g")
                .font(AiryTypography.caption)
                .foregroundStyle(SoftPalette.textSecondary)
        }
    }
}

struct PuffTag: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(AiryTypography.captionMedium)
            .padding(.horizontal, CloudSpacing.sm)
            .padding(.vertical, CloudSpacing.xxs)
            .background(color.opacity(0.18))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

struct SectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(AiryTypography.title3)
            .foregroundStyle(SoftPalette.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
