import SwiftUI
import CoreData

struct BookmarkDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @ObservedObject var entity: BookmarkEntity
    @AppStorage("appLanguage") private var appLanguage = AppStrings.preferredDefaultLanguage
    @AppStorage("openLinksIn") private var openLinksIn = "Safari"

    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    @State private var showShareSheet = false
    @State private var showInAppBrowser = false
    @State private var urlCopied = false

    var body: some View {
        ZStack {
            AppTheme.Colors.paleBackground.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AppTheme.Spacing.md) {
                    heroCard
                    actionRow
                    urlCard
                    if !entity.descriptionText.isEmpty { notesCard }
                    if !entity.tagList.isEmpty { tagsCard }
                    metaCard
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.top, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.tabBarClearance)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    Button {
                        toggleFavorite()
                    } label: {
                        Image(systemName: entity.isFavorite ? "star.fill" : "star")
                            .foregroundColor(entity.isFavorite ? AppTheme.Colors.favoriteGold : AppTheme.Colors.primaryBlue)
                    }
                    .accessibilityLabel(entity.isFavorite ? AppStrings.unfavorite : AppStrings.favorite)

                    Menu {
                        Button { showEditSheet = true } label: {
                            Label(AppStrings.edit, systemImage: "pencil")
                        }
                        Button { showShareSheet = true } label: {
                            Label(AppStrings.share, systemImage: "square.and.arrow.up")
                        }
                        Divider()
                        Button(role: .destructive) { showDeleteAlert = true } label: {
                            Label(AppStrings.delete, systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(AppTheme.Colors.primaryBlue)
                    }
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            BookmarkFormView(editing: entity)
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [entity.url])
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showInAppBrowser) {
            if let url = URL(string: entity.url) {
                SafariView(url: url).ignoresSafeArea()
            }
        }
        .alert(AppStrings.deleteBookmark, isPresented: $showDeleteAlert) {
            Button(AppStrings.delete, role: .destructive) { deleteAndDismiss() }
            Button(AppStrings.cancel, role: .cancel) {}
        } message: {
            Text("\"\(entity.displayTitle)\"\(AppStrings.willBeRemoved)")
        }
        .sensoryFeedback(.success, trigger: urlCopied)
    }

    private var heroCard: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
            DomainIconView(domain: entity.domain, size: 60)

            VStack(alignment: .leading, spacing: 6) {
                Text(entity.displayTitle)
                    .font(AppTheme.Typography.title3(weight: .bold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Button { openLink() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "link")
                            .font(.system(size: 11, weight: .semibold))
                        Text(entity.domain)
                            .font(AppTheme.Typography.footnote(weight: .medium))
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundColor(AppTheme.Colors.primaryBlue)
                }
                .buttonStyle(.plain)
            }

            Spacer(minLength: 0)
        }
        .appCardStyle(padding: AppTheme.Spacing.lg)
    }

    private var actionRow: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Button(action: openLink) {
                VStack(spacing: 5) {
                    Image(systemName: "safari.fill")
                        .font(.system(size: 20, weight: .semibold))
                    Text(AppStrings.open)
                        .font(AppTheme.Typography.caption(weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .foregroundColor(.white)
                .background(AppTheme.Gradients.primary)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            }
            .buttonStyle(ScalePressButtonStyle())

            Button(action: copyURL) {
                VStack(spacing: 5) {
                    Image(systemName: urlCopied ? "checkmark" : "doc.on.doc.fill")
                        .font(.system(size: 20, weight: .semibold))
                    Text(urlCopied ? AppStrings.copied : AppStrings.copy)
                        .font(AppTheme.Typography.caption(weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .foregroundColor(AppTheme.Colors.primaryBlue)
                .background(AppTheme.Colors.lightBlue)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            }
            .buttonStyle(ScalePressButtonStyle())
            .animation(AppTheme.Motion.snappy, value: urlCopied)

            Button {
                Haptics.light()
                showShareSheet = true
            } label: {
                VStack(spacing: 5) {
                    Image(systemName: "square.and.arrow.up.fill")
                        .font(.system(size: 20, weight: .semibold))
                    Text(AppStrings.share)
                        .font(AppTheme.Typography.caption(weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .foregroundColor(AppTheme.Colors.primaryBlue)
                .background(AppTheme.Colors.lightBlue)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            }
            .buttonStyle(ScalePressButtonStyle())
        }
    }

    private var urlCard: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Label(AppStrings.fullURL, systemImage: "link")
                .font(AppTheme.Typography.caption(weight: .semibold))
                .foregroundColor(AppTheme.Colors.textSecondary)

            Text(entity.url)
                .font(AppTheme.Typography.footnote())
                .foregroundColor(AppTheme.Colors.primaryBlue)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .appCardStyle()
        .onTapGesture { openLink() }
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Label(AppStrings.notes, systemImage: "note.text")
                .font(AppTheme.Typography.caption(weight: .semibold))
                .foregroundColor(AppTheme.Colors.textSecondary)

            Text(entity.descriptionText)
                .font(AppTheme.Typography.subheadline())
                .foregroundColor(AppTheme.Colors.textPrimary)
                .lineSpacing(3)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .appCardStyle()
    }

    private var tagsCard: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Label(AppStrings.tagsLabel, systemImage: "tag.fill")
                .font(AppTheme.Typography.caption(weight: .semibold))
                .foregroundColor(AppTheme.Colors.textSecondary)

            FlowLayout(spacing: AppTheme.Spacing.sm) {
                ForEach(entity.tagList, id: \.self) { tag in
                    TagChip(tag: tag)
                }
            }
        }
        .appCardStyle()
    }

    private var metaCard: some View {
        VStack(spacing: 0) {
            metaRow(icon: "calendar", label: AppStrings.added,
                    value: entity.dateCreated.formatted(date: .abbreviated, time: .shortened))

            if entity.lastModified.timeIntervalSince(entity.dateCreated) > 5 {
                Divider().padding(.leading, 36)
                metaRow(icon: "pencil", label: AppStrings.edited,
                        value: entity.lastModified.formatted(date: .abbreviated, time: .shortened))
            }

            if let lastVisited = entity.lastVisited {
                Divider().padding(.leading, 36)
                metaRow(icon: "eye", label: AppStrings.lastVisited,
                        value: lastVisited.formatted(date: .abbreviated, time: .shortened))
            }
        }
        .appCardStyle()
    }

    private func metaRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.Colors.primaryBlue)
                .frame(width: 20)

            Text(label)
                .font(AppTheme.Typography.footnote(weight: .semibold))
                .foregroundColor(AppTheme.Colors.textSecondary)

            Spacer()

            Text(value)
                .font(AppTheme.Typography.footnote())
                .foregroundColor(AppTheme.Colors.textPrimary)
        }
        .padding(.vertical, AppTheme.Spacing.sm)
    }

    private func openLink() {
        BookmarkLinkOpener.open(
            entity,
            inApp: openLinksIn == "In-App Browser",
            context: viewContext
        ) {
            showInAppBrowser = true
        }
    }

    private func copyURL() {
        ClipboardService.copyToClipboard(entity.url)
        Haptics.success()
        urlCopied = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { urlCopied = false }
    }

    private func toggleFavorite() {
        withAnimation(AppTheme.Motion.bouncy) {
            try? entity.toggleFavorite(in: viewContext)
        }
        Haptics.light()
    }

    private func deleteAndDismiss() {
        try? BookmarkService.delete(entity, in: viewContext)
        Haptics.warning()
        dismiss()
    }
}

#Preview {
    NavigationStack {
        let ctx = PersistenceController.preview.container.viewContext
        let entity = (try! ctx.fetch(BookmarkEntity.fetchRequest())).first!
        BookmarkDetailView(entity: entity)
            .environment(\.managedObjectContext, ctx)
    }
}
