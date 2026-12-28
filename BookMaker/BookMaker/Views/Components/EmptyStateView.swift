import SwiftUI

struct EmptyStateView: View {
    var title: String = AppStrings.emptyHeadline1
    var accent: String = AppStrings.emptyHeadline2
    var message: String = AppStrings.emptyDescription
    var buttonTitle: String = AppStrings.addYourFirstBookmark
    var buttonIcon: String = "plus"
    var systemImage: String = "bookmark.fill"
    let action: () -> Void

    @State private var appeared = false
    @AppStorage("appLanguage") private var appLanguage = AppStrings.preferredDefaultLanguage

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: AppTheme.Spacing.xl) {
                illustration
                    .scaleEffect(appeared ? 1 : 0.92)
                    .opacity(appeared ? 1 : 0)

                headlineBlock
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 12)

                PrimaryGradientButton(buttonTitle, icon: buttonIcon, action: action)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 16)
            }
            .padding(.horizontal, AppTheme.Spacing.xl)

            Spacer()
            Spacer().frame(height: AppTheme.Spacing.tabBarClearance)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(AppTheme.Motion.gentle.delay(0.05)) {
                appeared = true
            }
        }
    }

    private var illustration: some View {
        ZStack {
            Circle()
                .fill(AppTheme.Colors.lightBlue.opacity(0.55))
                .frame(width: 140, height: 140)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            AppTheme.Colors.lightBlue,
                            AppTheme.Colors.primaryBlue.opacity(0.16)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 62
                    )
                )
                .frame(width: 110, height: 110)

            Image(systemName: systemImage)
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(AppTheme.Gradients.primary)
                .symbolRenderingMode(.hierarchical)

            sparkle(offset: CGSize(width: 52, height: -42), size: 10, opacity: 0.55)
            sparkle(offset: CGSize(width: -50, height: -28), size: 7, opacity: 0.38)
            sparkle(offset: CGSize(width: 38, height: 50), size: 8, opacity: 0.42)
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func sparkle(offset: CGSize, size: CGFloat, opacity: Double) -> some View {
        Image(systemName: "sparkle")
            .font(.system(size: size))
            .foregroundColor(AppTheme.Colors.primaryBlue)
            .opacity(opacity)
            .offset(offset)
    }

    private var headlineBlock: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            VStack(spacing: 2) {
                Text(title)
                    .font(AppTheme.Typography.title(weight: .bold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Text(accent)
                    .font(AppTheme.Typography.title(weight: .bold))
                    .foregroundColor(AppTheme.Colors.primaryBlue)
            }
            .multilineTextAlignment(.center)

            Text(message)
                .font(AppTheme.Typography.subheadline())
                .foregroundColor(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
    }
}

#Preview {
    EmptyStateView {}
        .background(AppTheme.Colors.paleBackground)
}
