import SwiftUI
import SafariServices
import UIKit

// MARK: - PrimaryGradientButton

struct PrimaryGradientButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button {
            Haptics.medium()
            action()
        } label: {
            HStack(spacing: AppTheme.Spacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(AppTheme.Typography.subheadline(weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .foregroundColor(.white)
            .background(AppTheme.Gradients.primary)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .shadow(
                color: AppTheme.Colors.primaryBlue.opacity(0.32),
                radius: 12, x: 0, y: 6
            )
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}

struct ScalePressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(AppTheme.Motion.snappy, value: configuration.isPressed)
    }
}

// MARK: - SearchBarView

struct SearchBarView: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppTheme.Colors.textSecondary)
                .font(.system(size: 15, weight: .semibold))

            TextField(placeholder, text: $text)
                .font(AppTheme.Typography.subheadline())
                .foregroundColor(AppTheme.Colors.textPrimary)
                .submitLabel(.search)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !text.isEmpty {
                Button {
                    Haptics.light()
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .font(.system(size: 16))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(AppStrings.clearSearch)
            }
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, 11)
        .background(AppTheme.Colors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .stroke(AppTheme.Colors.cardStroke, lineWidth: 1)
        )
        .shadow(color: AppTheme.Colors.cardShadow.opacity(0.7), radius: 8, x: 0, y: 2)
    }
}

// MARK: - FilterChip

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.selection()
            action()
        } label: {
            Text(label)
                .font(AppTheme.Typography.footnote(weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? .white : AppTheme.Colors.textPrimary)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, 7)
                .background(
                    isSelected
                        ? AnyShapeStyle(AppTheme.Colors.primaryBlue)
                        : AnyShapeStyle(AppTheme.Colors.cardBackground)
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(
                        isSelected ? Color.clear : AppTheme.Colors.divider,
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(.plain)
        .animation(AppTheme.Motion.snappy, value: isSelected)
    }
}

// MARK: - TagChip

struct TagChip: View {
    let tag: String
    var onRemove: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 4) {
            Text(tag)
                .font(AppTheme.Typography.caption(weight: .medium))
                .foregroundColor(AppTheme.Colors.primaryBlue)
                .lineLimit(1)

            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(AppTheme.Colors.primaryBlue.opacity(0.7))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.vertical, 5)
        .background(AppTheme.Colors.lightBlue)
        .clipShape(Capsule())
    }
}

// MARK: - FormCard

struct FormCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(AppTheme.Spacing.lg)
            .background(AppTheme.Colors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .stroke(AppTheme.Colors.cardStroke, lineWidth: 1)
            )
            .shadow(color: AppTheme.Colors.cardShadow.opacity(0.7), radius: 10, x: 0, y: 3)
    }
}

// MARK: - SectionLabel

struct SectionLabel: View {
    let text: String
    let icon: String

    var body: some View {
        Label(text, systemImage: icon)
            .font(AppTheme.Typography.footnote(weight: .semibold))
            .foregroundColor(AppTheme.Colors.textPrimary)
    }
}

// MARK: - PrivacyInfoCard

struct PrivacyInfoCard: View {
    @AppStorage("appLanguage") private var appLanguage = AppStrings.preferredDefaultLanguage

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(AppTheme.Colors.lightBlue)
                    .frame(width: 40, height: 40)
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.primaryBlue)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(AppStrings.privateSecure)
                    .font(AppTheme.Typography.footnote(weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Text(AppStrings.bookmarksStayOnDevice)
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(AppTheme.Spacing.md)
        .background(AppTheme.Colors.lightBlue.opacity(0.42))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
    }
}

// MARK: - DomainIconView

struct DomainIconView: View {
    let domain: String
    var size: CGFloat = 48

    private var initial: String {
        String(domain.prefix(1)).uppercased()
    }

    private var faviconURL: URL? {
        URL(string: "https://www.google.com/s2/favicons?domain=\(domain)&sz=128")
    }

    var body: some View {
        AsyncImage(url: faviconURL) { phase in
            switch phase {
            case .success(let image):
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                        .fill(AppTheme.Colors.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                                .stroke(AppTheme.Colors.divider, lineWidth: 1)
                        )
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: size * 0.62, height: size * 0.62)
                }
            default:
                fallbackIcon
            }
        }
        .frame(width: size, height: size)
    }

    private var fallbackIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(AppTheme.Gradients.primary)
            Text(initial)
                .font(.system(size: size * 0.40, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

// MARK: - BookmarkGridCell

struct BookmarkGridCell: View {
    @ObservedObject var entity: BookmarkEntity

    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            DomainIconView(domain: entity.domain, size: 58)
                .overlay(alignment: .topTrailing) {
                    if entity.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(AppTheme.Colors.favoriteGold)
                            .padding(4)
                            .background(AppTheme.Colors.cardBackground)
                            .clipShape(Circle())
                            .offset(x: 4, y: -4)
                    }
                }

            Text(entity.displayTitle)
                .font(AppTheme.Typography.caption(weight: .semibold))
                .foregroundColor(AppTheme.Colors.textPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            Text(entity.domain)
                .font(AppTheme.Typography.caption())
                .foregroundColor(AppTheme.Colors.textSecondary)
                .lineLimit(1)
        }
        .padding(.vertical, AppTheme.Spacing.md)
        .padding(.horizontal, AppTheme.Spacing.sm)
        .frame(maxWidth: .infinity)
        .background(AppTheme.Colors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .stroke(AppTheme.Colors.cardStroke, lineWidth: 1)
        )
        .shadow(color: AppTheme.Colors.cardShadow.opacity(0.65), radius: 8, x: 0, y: 3)
    }
}

// MARK: - SectionHeaderLabel

struct SectionHeaderLabel: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(AppTheme.Typography.caption(weight: .semibold))
            .foregroundColor(AppTheme.Colors.textSecondary)
            .tracking(0.6)
    }
}

// MARK: - FlowLayout

struct FlowLayout: Layout {
    var spacing: CGFloat = AppTheme.Spacing.sm

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let totalHeight = rows.reduce(0.0) { acc, row in
            acc + (row.map { $0.size.height }.max() ?? 0)
        } + max(0, CGFloat(rows.count - 1)) * spacing
        return CGSize(width: proposal.width ?? 0, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = row.map { $0.size.height }.max() ?? 0
            for item in row {
                item.subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(item.size))
                x += item.size.width + spacing
            }
            y += rowHeight + spacing
        }
    }

    private struct SubviewItem {
        let subview: LayoutSubview
        let size: CGSize
    }

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[SubviewItem]] {
        let maxWidth = proposal.width ?? 0
        var rows: [[SubviewItem]] = [[]]
        var rowWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth, !rows[rows.count - 1].isEmpty {
                rows.append([])
                rowWidth = 0
            }
            rows[rows.count - 1].append(SubviewItem(subview: subview, size: size))
            rowWidth += size.width + spacing
        }
        return rows
    }
}

// MARK: - SafariView

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.preferredControlTintColor = UIColor(red: 0.04, green: 0.52, blue: 1.00, alpha: 1)
        return controller
    }
    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}

// MARK: - ShareSheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

// MARK: - Link Opener

enum BookmarkLinkOpener {
    static func open(_ entity: BookmarkEntity, inApp: Bool, context: NSManagedObjectContext, showInApp: () -> Void) {
        guard let url = URL(string: entity.url) else { return }
        try? entity.recordVisit(in: context)
        Haptics.light()
        if inApp {
            showInApp()
        } else {
            UIApplication.shared.open(url)
        }
    }
}
