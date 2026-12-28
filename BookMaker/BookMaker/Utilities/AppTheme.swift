import SwiftUI

struct AppTheme {

    // MARK: - Colors
    struct Colors {
        static let primaryBlue  = Color(red: 0.04, green: 0.52, blue: 1.00)
        static let deepBlue     = Color(red: 0.00, green: 0.34, blue: 0.85)
        static let cobalt       = Color(red: 0.00, green: 0.22, blue: 0.65)
        static let errorRed     = Color(red: 0.90, green: 0.22, blue: 0.21)
        static let successGreen = Color(red: 0.18, green: 0.72, blue: 0.35)
        static let favoriteGold = Color(red: 0.98, green: 0.74, blue: 0.18)

        static let lightBlue = Color(UIColor { t in
            t.userInterfaceStyle == .dark
                ? UIColor(red: 0.16, green: 0.32, blue: 0.58, alpha: 1)
                : UIColor(red: 0.90, green: 0.95, blue: 1.00, alpha: 1)
        })
        static let paleBackground = Color(UIColor { t in
            t.userInterfaceStyle == .dark
                ? UIColor(red: 0.06, green: 0.08, blue: 0.13, alpha: 1)
                : UIColor(red: 0.95, green: 0.97, blue: 1.00, alpha: 1)
        })
        static let textPrimary = Color(UIColor { t in
            t.userInterfaceStyle == .dark
                ? UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1)
                : UIColor(red: 0.07, green: 0.09, blue: 0.15, alpha: 1)
        })
        static let textSecondary = Color(UIColor { t in
            t.userInterfaceStyle == .dark
                ? UIColor(red: 0.72, green: 0.76, blue: 0.84, alpha: 1)
                : UIColor(red: 0.38, green: 0.42, blue: 0.48, alpha: 1)
        })
        static let cardBackground = Color(UIColor { t in
            t.userInterfaceStyle == .dark
                ? UIColor(red: 0.11, green: 0.14, blue: 0.21, alpha: 1)
                : UIColor.white
        })
        static let divider = Color(UIColor { t in
            t.userInterfaceStyle == .dark
                ? UIColor(red: 0.24, green: 0.28, blue: 0.38, alpha: 1)
                : UIColor(red: 0.88, green: 0.90, blue: 0.93, alpha: 1)
        })
        static let cardStroke = Color(UIColor { t in
            t.userInterfaceStyle == .dark
                ? UIColor(white: 1.0, alpha: 0.08)
                : UIColor(white: 0.0, alpha: 0.04)
        })
        static let cardShadow = Color(UIColor { t in
            t.userInterfaceStyle == .dark
                ? UIColor(white: 0.0, alpha: 0.45)
                : UIColor(white: 0.0, alpha: 0.08)
        })
    }

    // MARK: - Gradients
    struct Gradients {
        static let primary = LinearGradient(
            colors: [Colors.primaryBlue, Colors.deepBlue],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        static let deep = LinearGradient(
            colors: [Colors.deepBlue, Colors.cobalt],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        static let softBlue = LinearGradient(
            colors: [Colors.lightBlue, Colors.paleBackground],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Spacing
    struct Spacing {
        static let xs:   CGFloat = 4
        static let sm:   CGFloat = 8
        static let md:   CGFloat = 12
        static let lg:   CGFloat = 16
        static let xl:   CGFloat = 24
        static let xxl:  CGFloat = 32
        static let xxxl: CGFloat = 48
        static let tabBarClearance: CGFloat = 108
    }

    // MARK: - Corner Radius
    struct Radius {
        static let sm:  CGFloat = 10
        static let md:  CGFloat = 14
        static let lg:  CGFloat = 18
        static let xl:  CGFloat = 22
        static let xxl: CGFloat = 28
        static let pill: CGFloat = 999
    }

    // MARK: - Motion
    struct Motion {
        static let snappy = Animation.spring(response: 0.32, dampingFraction: 0.78)
        static let bouncy = Animation.spring(response: 0.38, dampingFraction: 0.68)
        static let gentle = Animation.spring(response: 0.50, dampingFraction: 0.84)
    }

    // MARK: - Typography (Dynamic Type)
    struct Typography {
        static func largeTitle(weight: Font.Weight = .bold) -> Font {
            .largeTitle.weight(weight)
        }
        static func title(weight: Font.Weight = .bold) -> Font {
            .title.weight(weight)
        }
        static func title3(weight: Font.Weight = .semibold) -> Font {
            .title3.weight(weight)
        }
        static func headline(weight: Font.Weight = .semibold) -> Font {
            .headline.weight(weight)
        }
        static func body(weight: Font.Weight = .regular) -> Font {
            .body.weight(weight)
        }
        static func subheadline(weight: Font.Weight = .regular) -> Font {
            .subheadline.weight(weight)
        }
        static func footnote(weight: Font.Weight = .regular) -> Font {
            .footnote.weight(weight)
        }
        static func caption(weight: Font.Weight = .regular) -> Font {
            .caption.weight(weight)
        }
    }
}

// MARK: - View Modifiers

extension View {
    func appCardStyle(padding: CGFloat = AppTheme.Spacing.md) -> some View {
        self
            .padding(padding)
            .background(AppTheme.Colors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .stroke(AppTheme.Colors.cardStroke, lineWidth: 1)
            )
            .shadow(color: AppTheme.Colors.cardShadow, radius: 12, x: 0, y: 4)
    }

    func appPrimaryButtonStyle() -> some View {
        self
            .font(AppTheme.Typography.subheadline(weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(AppTheme.Colors.primaryBlue)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
    }

    func appSecondaryButtonStyle() -> some View {
        self
            .font(AppTheme.Typography.subheadline(weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(AppTheme.Colors.lightBlue)
            .foregroundColor(AppTheme.Colors.primaryBlue)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
    }

    func appInputStyle() -> some View {
        self
            .padding(AppTheme.Spacing.md)
            .background(AppTheme.Colors.paleBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                    .stroke(AppTheme.Colors.divider, lineWidth: 1)
            )
    }
}
