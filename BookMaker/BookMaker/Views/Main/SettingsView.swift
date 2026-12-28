import SwiftUI
import CoreData

struct SettingsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.openURL) private var openURL
    @FetchRequest(
        sortDescriptors: [SortDescriptor(\.dateCreated, order: .reverse)],
        predicate: NSPredicate(format: "isArchived == false")
    )
    private var allBookmarks: FetchedResults<BookmarkEntity>

    @AppStorage("appLanguage") private var appLanguage = AppStrings.preferredDefaultLanguage
    @AppStorage("bookmarkLayout") private var bookmarkLayout = "list"
    @AppStorage("colorScheme") private var colorScheme = "system"
    @AppStorage("openLinksIn") private var openLinksIn = "Safari"
    @AppStorage("defaultSortOption") private var defaultSortKey = BookmarkSortOption.dateCreatedNewest.rawValue
    @State private var showClearAlert = false
    @State private var showExportSheet = false
    @State private var exportFileURL: URL?

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.paleBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AppTheme.Spacing.xl) {
                        appHeader
                        generalSection
                        appearanceSection
                        dataSection
                        aboutSection
                        Spacer().frame(height: AppTheme.Spacing.tabBarClearance)
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.top, AppTheme.Spacing.md)
                }
            }
            .navigationTitle(AppStrings.settings)
            .navigationBarTitleDisplayMode(.large)
            .alert(AppStrings.clearAllConfirmTitle, isPresented: $showClearAlert) {
                Button(AppStrings.clearAllBookmarks, role: .destructive) {
                    allBookmarks.forEach { try? $0.softDelete(in: viewContext) }
                    Haptics.warning()
                }
                Button(AppStrings.cancel, role: .cancel) { }
            } message: {
                Text(AppStrings.clearAllConfirmMessage)
            }
            .sheet(isPresented: $showExportSheet) {
                if let url = exportFileURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    private func exportBookmarks() {
        struct ExportItem: Codable {
            let url: String
            let title: String
            let description: String
            let tags: [String]
            let isFavorite: Bool
            let dateCreated: String
        }

        let formatter = ISO8601DateFormatter()
        let items = allBookmarks.map { bm in
            ExportItem(
                url: bm.url,
                title: bm.title,
                description: bm.descriptionText,
                tags: bm.tagList,
                isFavorite: bm.isFavorite,
                dateCreated: formatter.string(from: bm.dateCreated)
            )
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(items) else { return }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("BookMaker-bookmarks.json")
        do {
            try data.write(to: tempURL, options: .atomic)
            exportFileURL = tempURL
            showExportSheet = true
            Haptics.success()
        } catch {
            Haptics.error()
        }
    }

    private var appHeader: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    .fill(AppTheme.Gradients.primary)
                    .frame(width: 58, height: 58)
                Image(systemName: "bookmark.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("BookMaker")
                    .font(AppTheme.Typography.title3(weight: .bold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Text(AppStrings.appSubtitle)
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(AppStrings.localStorageNote)
                    .font(AppTheme.Typography.caption(weight: .medium))
                    .foregroundColor(AppTheme.Colors.primaryBlue)
            }

            Spacer()
        }
        .appCardStyle(padding: AppTheme.Spacing.md)
    }

    private var generalSection: some View {
        SettingsGroupCard(title: AppStrings.generalSection) {
            VStack(spacing: 0) {
                settingsPickerRow(
                    icon: "square.grid.2x2", iconColor: Color.purple,
                    label: AppStrings.displayStyle,
                    selection: $bookmarkLayout,
                    options: [(AppStrings.listStyle, "list"), (AppStrings.gridStyle, "grid")]
                )
                SettingsDivider()
                settingsPickerRow(
                    icon: "globe", iconColor: Color.teal,
                    label: AppStrings.openLinksIn,
                    selection: $openLinksIn,
                    options: [(AppStrings.safariOption, "Safari"), (AppStrings.inAppBrowserOption, "In-App Browser")]
                )
                SettingsDivider()
                settingsPickerRow(
                    icon: "arrow.up.arrow.down", iconColor: AppTheme.Colors.deepBlue,
                    label: AppStrings.defaultSort,
                    selection: $defaultSortKey,
                    options: BookmarkSortOption.allCases.map { ($0.displayName, $0.rawValue) }
                )
            }
        }
    }

    private var appearanceSection: some View {
        SettingsGroupCard(title: AppStrings.appearanceSection) {
            VStack(spacing: AppTheme.Spacing.md) {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    HStack {
                        SettingsIcon(name: "moon.stars.fill", color: Color.indigo)
                        Text(AppStrings.appearanceModeLabel)
                            .font(AppTheme.Typography.subheadline(weight: .medium))
                            .foregroundColor(AppTheme.Colors.textPrimary)
                        Spacer()
                    }

                    HStack(spacing: AppTheme.Spacing.sm) {
                        AppearanceModeButton(label: AppStrings.systemMode, value: "system", selection: $colorScheme)
                        AppearanceModeButton(label: AppStrings.lightMode, value: "light", selection: $colorScheme)
                        AppearanceModeButton(label: AppStrings.darkModeOption, value: "dark", selection: $colorScheme)
                    }
                }
                .padding(AppTheme.Spacing.md)

                Divider()
                    .padding(.leading, AppTheme.Spacing.md)

                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    HStack {
                        SettingsIcon(name: "globe", color: AppTheme.Colors.deepBlue)
                        Text(AppStrings.languageLabel)
                            .font(AppTheme.Typography.subheadline(weight: .medium))
                            .foregroundColor(AppTheme.Colors.textPrimary)
                        Spacer()
                    }

                    Picker(AppStrings.languageLabel, selection: $appLanguage) {
                        Text(AppStrings.english).tag("en")
                        Text(AppStrings.japanese).tag("ja")
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: appLanguage) { _, _ in
                        Haptics.selection()
                    }
                }
                .padding(AppTheme.Spacing.md)
            }
        }
    }

    private var dataSection: some View {
        SettingsGroupCard(title: AppStrings.dataSection) {
            VStack(spacing: 0) {
                settingsActionRow(icon: "square.and.arrow.up", iconColor: Color.indigo,
                                  label: AppStrings.exportBookmarks) {
                    exportBookmarks()
                }
                SettingsDivider()
                settingsActionRow(icon: "trash.fill", iconColor: Color.red,
                                  label: AppStrings.clearAllBookmarks, isDestructive: true) {
                    showClearAlert = true
                }
            }
        }
    }

    private var aboutSection: some View {
        SettingsGroupCard(title: AppStrings.about) {
            VStack(spacing: 0) {
                HStack {
                    SettingsIcon(name: "app.badge.fill", color: AppTheme.Colors.primaryBlue)
                    Text(AppStrings.version)
                        .font(AppTheme.Typography.subheadline(weight: .medium))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    Spacer()
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        .font(AppTheme.Typography.subheadline())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
                .padding(AppTheme.Spacing.md)

                SettingsDivider()

                settingsLinkRow(
                    icon: "envelope.fill",
                    iconColor: Color.orange,
                    label: AppStrings.contactSupport,
                    urlString: Constants.URLs.supportPage
                )

                SettingsDivider()

                settingsLinkRow(
                    icon: "hand.raised.fill",
                    iconColor: Color.purple,
                    label: AppStrings.privacyPolicy,
                    urlString: Constants.URLs.privacyPolicy
                )
            }
        }
    }

    private func settingsActionRow(icon: String, iconColor: Color, label: String,
                                   isDestructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.light()
            action()
        } label: {
            HStack {
                SettingsIcon(name: icon, color: iconColor)
                Text(label)
                    .font(AppTheme.Typography.subheadline(weight: .medium))
                    .foregroundColor(isDestructive ? .red : AppTheme.Colors.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            .padding(AppTheme.Spacing.md)
        }
        .buttonStyle(.plain)
    }

    private func settingsLinkRow(icon: String, iconColor: Color, label: String, urlString: String) -> some View {
        Button {
            Haptics.light()
            if let url = URL(string: urlString) {
                openURL(url)
            }
        } label: {
            HStack {
                SettingsIcon(name: icon, color: iconColor)
                Text(label)
                    .font(AppTheme.Typography.subheadline(weight: .medium))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            .padding(AppTheme.Spacing.md)
        }
        .buttonStyle(.plain)
    }

    private func settingsPickerRow(icon: String, iconColor: Color, label: String,
                                   selection: Binding<String>, options: [(String, String)]) -> some View {
        HStack(spacing: AppTheme.Spacing.md) {
            SettingsIcon(name: icon, color: iconColor)
            Picker(label, selection: selection) {
                ForEach(options, id: \.1) { opt in
                    Text(opt.0).tag(opt.1)
                }
            }
            .tint(AppTheme.Colors.primaryBlue)
            .onChange(of: selection.wrappedValue) { _, _ in
                Haptics.selection()
            }
            Spacer(minLength: 0)
        }
        .padding(AppTheme.Spacing.md)
    }
}

struct AppearanceModeButton: View {
    let label: String
    let value: String
    @Binding var selection: String

    private var isSelected: Bool { selection == value }

    var body: some View {
        Button {
            withAnimation(AppTheme.Motion.snappy) {
                selection = value
            }
            Haptics.selection()
        } label: {
            Text(label)
                .font(AppTheme.Typography.subheadline(weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? AppTheme.Colors.primaryBlue : AppTheme.Colors.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                        .fill(isSelected ? AppTheme.Colors.lightBlue : AppTheme.Colors.paleBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                        .stroke(
                            isSelected ? AppTheme.Colors.primaryBlue.opacity(0.4) : AppTheme.Colors.divider,
                            lineWidth: 1.5
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

struct SettingsGroupCard<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            SectionHeaderLabel(title: title)
                .padding(.horizontal, AppTheme.Spacing.xs)

            content
                .background(AppTheme.Colors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                        .stroke(AppTheme.Colors.cardStroke, lineWidth: 1)
                )
                .shadow(color: AppTheme.Colors.cardShadow.opacity(0.65), radius: 10, x: 0, y: 3)
        }
    }
}

struct SettingsIcon: View {
    let name: String
    let color: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(color)
                .frame(width: 30, height: 30)
            Image(systemName: name)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

struct SettingsDivider: View {
    var body: some View {
        Divider().padding(.leading, 50)
    }
}

#Preview {
    SettingsView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
