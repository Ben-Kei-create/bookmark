import SwiftUI
import CoreData

struct BookmarkRow: View {
    @ObservedObject var entity: BookmarkEntity
    @Environment(\.managedObjectContext) private var viewContext
    @AppStorage("appLanguage") private var appLanguage = AppStrings.preferredDefaultLanguage

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
                DomainIconView(domain: entity.domain, size: 48)

                VStack(alignment: .leading, spacing: 5) {
                    Text(entity.displayTitle)
                        .font(AppTheme.Typography.headline())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 5) {
                        Image(systemName: "link")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(AppTheme.Colors.primaryBlue)
                        Text(entity.domain)
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.textSecondary)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 8)

                Button {
                    toggleFavorite()
                } label: {
                    Image(systemName: entity.isFavorite ? "star.fill" : "star")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(entity.isFavorite ? AppTheme.Colors.favoriteGold : AppTheme.Colors.textSecondary)
                        .scaleEffect(entity.isFavorite ? 1.08 : 1.0)
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(entity.isFavorite ? AppStrings.unfavorite : AppStrings.favorite)
            }

            if !entity.descriptionText.isEmpty {
                Text(entity.descriptionText)
                    .font(AppTheme.Typography.footnote())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .lineLimit(2)
                    .lineSpacing(2)
                    .padding(.leading, 60)
            }

            HStack(spacing: AppTheme.Spacing.sm) {
                let tags = entity.tagList.prefix(2)
                if !tags.isEmpty {
                    ForEach(Array(tags), id: \.self) { tag in
                        TagChip(tag: tag)
                    }
                    if entity.tagList.count > 2 {
                        Text("+\(entity.tagList.count - 2)")
                            .font(AppTheme.Typography.caption(weight: .medium))
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                }

                Spacer()

                Text(Self.dateFormatter.string(from: entity.dateCreated))
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            .padding(.leading, 60)
        }
        .padding(AppTheme.Spacing.lg)
        .background(AppTheme.Colors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .stroke(AppTheme.Colors.cardStroke, lineWidth: 1)
        )
        .shadow(color: AppTheme.Colors.cardShadow.opacity(0.7), radius: 10, x: 0, y: 3)
        .animation(AppTheme.Motion.snappy, value: entity.isFavorite)
    }

    private func toggleFavorite() {
        withAnimation(AppTheme.Motion.bouncy) {
            try? entity.toggleFavorite(in: viewContext)
        }
        Haptics.light()
    }
}

#Preview {
    VStack(spacing: AppTheme.Spacing.md) {
        BookmarkRow(entity: {
            let ctx = PersistenceController.preview.container.viewContext
            return (try! ctx.fetch(BookmarkEntity.fetchRequest())).first!
        }())
    }
    .padding(AppTheme.Spacing.lg)
    .background(AppTheme.Colors.paleBackground)
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
