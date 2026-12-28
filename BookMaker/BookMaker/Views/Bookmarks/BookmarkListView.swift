import SwiftUI
import CoreData

struct BookmarkListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @FetchRequest(
        sortDescriptors: [SortDescriptor(\.dateCreated, order: .reverse)],
        predicate: NSPredicate(format: "isArchived == false")
    )
    private var allBookmarks: FetchedResults<BookmarkEntity>

    @AppStorage("appLanguage") private var appLanguage = AppStrings.preferredDefaultLanguage
    @AppStorage("bookmarkLayout") private var bookmarkLayout = "list"
    @AppStorage("defaultSortOption") private var defaultSortKey = BookmarkSortOption.dateCreatedNewest.rawValue
    @AppStorage("openLinksIn") private var openLinksIn = "Safari"

    @State private var searchText = ""
    @State private var sortOption: BookmarkSortOption = .dateCreatedNewest
    @State private var showAddSheet = false
    @State private var filterFavoritesOnly = false
    @State private var pendingDelete: BookmarkEntity?
    @State private var inAppURL: URL?
    @State private var showInAppBrowser = false

    private var displayBookmarks: [BookmarkEntity] {
        var result = Array(allBookmarks)

        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(q)
                || $0.descriptionText.lowercased().contains(q)
                || $0.url.lowercased().contains(q)
                || ($0.tags ?? "").lowercased().contains(q)
            }
        }

        if filterFavoritesOnly {
            result = result.filter { $0.isFavorite }
        }

        return sorted(result)
    }

    private var groupedBookmarks: [(key: String, items: [BookmarkEntity])] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let yesterday = cal.date(byAdding: .day, value: -1, to: today)!

        var groups: [String: [BookmarkEntity]] = [:]
        for bm in displayBookmarks {
            let day = cal.startOfDay(for: bm.dateCreated)
            let key: String
            if day == today { key = AppStrings.today }
            else if day == yesterday { key = AppStrings.yesterday }
            else { key = AppStrings.earlier }
            groups[key, default: []].append(bm)
        }

        return [AppStrings.today, AppStrings.yesterday, AppStrings.earlier]
            .compactMap { key in groups[key].map { (key: key, items: $0) } }
    }

    private var usesDateGrouping: Bool {
        sortOption == .dateCreatedNewest || sortOption == .dateCreatedOldest
    }

    private var gridColumns: [GridItem] {
        let count = horizontalSizeClass == .regular ? 4 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 12), count: count)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.paleBackground.ignoresSafeArea()

                if allBookmarks.isEmpty {
                    EmptyStateView { showAddSheet = true }
                } else {
                    VStack(spacing: 0) {
                        VStack(spacing: AppTheme.Spacing.sm) {
                            SearchBarView(
                                text: $searchText,
                                placeholder: AppStrings.searchPlaceholder
                            )
                            filterChips
                        }
                        .padding(.horizontal, AppTheme.Spacing.lg)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .background(AppTheme.Colors.paleBackground)

                        if displayBookmarks.isEmpty {
                            filteredEmptyState
                        } else if bookmarkLayout == "grid" {
                            bookmarkGrid
                        } else {
                            bookmarkList
                        }
                    }
                }
            }
            .navigationTitle(AppStrings.bookmarks)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !allBookmarks.isEmpty {
                        Button {
                            Haptics.medium()
                            showAddSheet = true
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(AppTheme.Colors.primaryBlue)
                                    .frame(width: 32, height: 32)
                                Image(systemName: "plus")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .accessibilityLabel(AppStrings.addNewBookmark)
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    if !allBookmarks.isEmpty {
                        sortMenu
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                BookmarkFormView()
            }
            .fullScreenCover(isPresented: $showInAppBrowser) {
                if let inAppURL {
                    SafariView(url: inAppURL).ignoresSafeArea()
                }
            }
            .alert(AppStrings.deleteBookmark, isPresented: .init(
                get: { pendingDelete != nil },
                set: { if !$0 { pendingDelete = nil } }
            )) {
                Button(AppStrings.delete, role: .destructive) {
                    if let bm = pendingDelete { deleteBookmark(bm) }
                }
                Button(AppStrings.cancel, role: .cancel) {}
            } message: {
                Text("\"\(pendingDelete?.displayTitle ?? "")\"\(AppStrings.willBeRemoved)")
            }
            .onAppear {
                if let stored = BookmarkSortOption(rawValue: defaultSortKey) {
                    sortOption = stored
                }
            }
            .onChange(of: defaultSortKey) { _, newValue in
                if let stored = BookmarkSortOption(rawValue: newValue) {
                    sortOption = stored
                }
            }
        }
    }

    private var filteredEmptyState: some View {
        Group {
            if filterFavoritesOnly && searchText.isEmpty {
                EmptyStateView(
                    title: AppStrings.noFavorites,
                    accent: AppStrings.favorites,
                    message: AppStrings.noFavoritesHint,
                    buttonTitle: AppStrings.showAll,
                    buttonIcon: "square.grid.2x2",
                    systemImage: "star"
                ) {
                    withAnimation(AppTheme.Motion.snappy) { filterFavoritesOnly = false }
                }
            } else {
                EmptyStateView(
                    title: AppStrings.noSearchResults,
                    accent: searchText.isEmpty ? AppStrings.bookmarks : "“\(searchText)”",
                    message: AppStrings.noSearchResultsHint,
                    buttonTitle: AppStrings.clearSearch,
                    buttonIcon: "xmark",
                    systemImage: "magnifyingglass"
                ) {
                    searchText = ""
                    filterFavoritesOnly = false
                }
            }
        }
    }

    private func deleteBookmark(_ entity: BookmarkEntity) {
        try? entity.softDelete(in: viewContext)
        Haptics.warning()
        pendingDelete = nil
    }

    private var filterChips: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            FilterChip(label: AppStrings.all, isSelected: !filterFavoritesOnly) {
                withAnimation(AppTheme.Motion.snappy) { filterFavoritesOnly = false }
            }
            FilterChip(label: AppStrings.favorites, isSelected: filterFavoritesOnly) {
                withAnimation(AppTheme.Motion.snappy) { filterFavoritesOnly = true }
            }
            Spacer()
            Text("\(displayBookmarks.count)\(AppStrings.bookmarkCount)")
                .font(AppTheme.Typography.caption(weight: .medium))
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
    }

    private var bookmarkGrid: some View {
        ScrollView {
            LazyVGrid(columns: gridColumns, spacing: 12) {
                ForEach(displayBookmarks) { bookmark in
                    NavigationLink {
                        BookmarkDetailView(entity: bookmark)
                    } label: {
                        BookmarkGridCell(entity: bookmark)
                    }
                    .buttonStyle(.plain)
                    .contextMenu { bookmarkMenu(bookmark) }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.top, AppTheme.Spacing.sm)
            .padding(.bottom, AppTheme.Spacing.tabBarClearance)
        }
    }

    private var bookmarkList: some View {
        List {
            if usesDateGrouping {
                ForEach(groupedBookmarks, id: \.key) { group in
                    Section {
                        ForEach(group.items) { bookmark in
                            listRow(bookmark)
                        }
                    } header: {
                        SectionHeaderLabel(title: group.key)
                            .textCase(nil)
                            .padding(.top, 4)
                    }
                }
            } else {
                ForEach(displayBookmarks) { bookmark in
                    listRow(bookmark)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .listRowSpacing(10)
        .safeAreaInset(edge: .bottom) {
            Color.clear.frame(height: AppTheme.Spacing.tabBarClearance - 24)
        }
    }

    private func listRow(_ bookmark: BookmarkEntity) -> some View {
        NavigationLink {
            BookmarkDetailView(entity: bookmark)
        } label: {
            BookmarkRow(entity: bookmark)
        }
        .buttonStyle(.plain)
        .navigationLinkIndicatorVisibility(.hidden)
        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                pendingDelete = bookmark
            } label: {
                Label(AppStrings.delete, systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button {
                openBookmark(bookmark)
            } label: {
                Label(AppStrings.open, systemImage: "safari")
            }
            .tint(AppTheme.Colors.primaryBlue)
        }
        .contextMenu { bookmarkMenu(bookmark) }
    }

    @ViewBuilder
    private func bookmarkMenu(_ bookmark: BookmarkEntity) -> some View {
        Button {
            openBookmark(bookmark)
        } label: {
            Label(openLinksIn == "In-App Browser" ? AppStrings.openInApp : AppStrings.openInSafari, systemImage: "safari")
        }
        Button {
            ClipboardService.copyToClipboard(bookmark.url)
            Haptics.success()
        } label: {
            Label(AppStrings.copyURL, systemImage: "doc.on.doc")
        }
        Button {
            try? bookmark.toggleFavorite(in: viewContext)
            Haptics.light()
        } label: {
            Label(bookmark.isFavorite ? AppStrings.unfavorite : AppStrings.favorite,
                  systemImage: bookmark.isFavorite ? "star.slash" : "star")
        }
        Divider()
        Button(role: .destructive) {
            pendingDelete = bookmark
        } label: {
            Label(AppStrings.delete, systemImage: "trash")
        }
    }

    private func openBookmark(_ bookmark: BookmarkEntity) {
        BookmarkLinkOpener.open(
            bookmark,
            inApp: openLinksIn == "In-App Browser",
            context: viewContext
        ) {
            inAppURL = URL(string: bookmark.url)
            showInAppBrowser = inAppURL != nil
        }
    }

    private var sortMenu: some View {
        Menu {
            ForEach(BookmarkSortOption.allCases) { option in
                Button {
                    withAnimation(AppTheme.Motion.snappy) { sortOption = option }
                    Haptics.selection()
                } label: {
                    HStack {
                        Text(option.displayName)
                        Spacer()
                        if sortOption == option {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppTheme.Colors.primaryBlue)
        }
        .accessibilityLabel(AppStrings.defaultSort)
    }

    private func sorted(_ bookmarks: [BookmarkEntity]) -> [BookmarkEntity] {
        switch sortOption {
        case .dateCreatedNewest: return bookmarks.sorted { $0.dateCreated > $1.dateCreated }
        case .dateCreatedOldest: return bookmarks.sorted { $0.dateCreated < $1.dateCreated }
        case .alphabetical:      return bookmarks.sorted { $0.displayTitle.lowercased() < $1.displayTitle.lowercased() }
        case .lastModified:      return bookmarks.sorted { $0.lastModified > $1.lastModified }
        }
    }
}

#Preview {
    BookmarkListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
