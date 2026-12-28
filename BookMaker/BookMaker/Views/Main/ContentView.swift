import SwiftUI
import CoreData

struct ContentView: View {
    @State private var selectedTab: AppTab = .bookmarks
    @AppStorage("colorScheme") private var colorScheme = "system"
    @AppStorage("appLanguage") private var appLanguage = AppStrings.preferredDefaultLanguage

    enum AppTab: CaseIterable, Equatable {
        case bookmarks, settings

        var icon: String {
            switch self {
            case .bookmarks: "bookmark.fill"
            case .settings:  "gearshape.fill"
            }
        }

        var label: String {
            switch self {
            case .bookmarks: AppStrings.bookmarks
            case .settings:  AppStrings.settings
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .bookmarks: BookmarkListView()
                case .settings:  SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .id(appLanguage)

            floatingTabBar
        }
        .ignoresSafeArea(edges: .bottom)
        .preferredColorScheme(preferredScheme)
        .tint(AppTheme.Colors.primaryBlue)
    }

    private var preferredScheme: ColorScheme? {
        switch colorScheme {
        case "dark":  return .dark
        case "light": return .light
        default:      return nil
        }
    }

    private var floatingTabBar: some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            ForEach(AppTab.allCases, id: \.label) { tab in
                tabButton(tab)
            }
        }
        .padding(6)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule()
                        .stroke(AppTheme.Colors.cardStroke, lineWidth: 1)
                )
                .shadow(color: AppTheme.Colors.cardShadow, radius: 18, x: 0, y: 8)
        )
        .padding(.horizontal, 48)
        .padding(.bottom, 22)
        .sensoryFeedback(.selection, trigger: selectedTab)
    }

    @ViewBuilder
    private func tabButton(_ tab: AppTab) -> some View {
        let isSelected = selectedTab == tab

        Button {
            withAnimation(AppTheme.Motion.snappy) {
                selectedTab = tab
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: tab.icon)
                    .font(.system(size: 15, weight: .semibold))

                if isSelected {
                    Text(tab.label)
                        .font(AppTheme.Typography.footnote(weight: .semibold))
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.85, anchor: .leading)),
                            removal:   .opacity.combined(with: .scale(scale: 0.85, anchor: .leading))
                        ))
                }
            }
            .foregroundColor(isSelected ? AppTheme.Colors.primaryBlue : AppTheme.Colors.textSecondary)
            .padding(.vertical, 10)
            .padding(.horizontal, isSelected ? 18 : 14)
            .background(
                Capsule().fill(isSelected ? AppTheme.Colors.lightBlue : Color.clear)
            )
        }
        .buttonStyle(.plain)
        .animation(AppTheme.Motion.snappy, value: isSelected)
        .accessibilityLabel(tab.label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
