import SwiftUI
import CoreData

@main
struct BookmarkApp: App {
    @StateObject private var persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if persistence.isReady {
                    ContentView()
                        .environment(\.managedObjectContext, persistence.container.viewContext)
                } else {
                    PersistenceErrorView(
                        message: persistence.loadErrorMessage ?? AppStrings.storageErrorMessage,
                        onRetry: { persistence.reload() }
                    )
                }
            }
            .onAppear {
                if UserDefaults.standard.string(forKey: "appLanguage") == nil {
                    UserDefaults.standard.set(AppStrings.preferredDefaultLanguage, forKey: "appLanguage")
                }
            }
        }
    }
}

final class PersistenceController: ObservableObject {
    static let shared = PersistenceController()

    let container: NSPersistentContainer
    @Published private(set) var isReady = false
    @Published private(set) var loadErrorMessage: String?

    static let appGroupID = "group.com.fumiakiMogi777.BookMaker"

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Bookmark")
        configureStore(inMemory: inMemory)
        loadStores()
    }

    func reload() {
        if container.persistentStoreCoordinator.persistentStores.isEmpty {
            loadStores()
        } else {
            isReady = true
            loadErrorMessage = nil
        }
    }

    private func configureStore(inMemory: Bool) {
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        } else if let groupURL = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupID) {
            let storeURL = groupURL.appendingPathComponent("Bookmark.sqlite")
            container.persistentStoreDescriptions = [NSPersistentStoreDescription(url: storeURL)]
        }

        container.persistentStoreDescriptions.forEach { desc in
            desc.shouldMigrateStoreAutomatically = true
            desc.shouldInferMappingModelAutomatically = true
            desc.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        }
    }

    private func loadStores() {
        container.loadPersistentStores { [weak self] _, error in
            let apply = {
                if let error {
                    self?.isReady = false
                    self?.loadErrorMessage = error.localizedDescription
                } else {
                    self?.container.viewContext.automaticallyMergesChangesFromParent = true
                    self?.container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
                    self?.container.viewContext.undoManager = nil
                    self?.isReady = true
                    self?.loadErrorMessage = nil
                }
            }
            if Thread.isMainThread {
                apply()
            } else {
                DispatchQueue.main.async(execute: apply)
            }
        }
    }

    // MARK: - Preview helper
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.container.viewContext

        let samples: [(String, String, String)] = [
            ("https://swift.org", "Swift.org", "The official Swift language website"),
            ("https://developer.apple.com", "Apple Developer", "Resources for building apps on Apple platforms"),
            ("https://www.hackingwithswift.com", "Hacking with Swift", "Free Swift tutorials and projects"),
            ("https://swiftui-lab.com", "SwiftUI Lab", "Deep dives into SwiftUI functionality"),
            ("https://pointfree.co", "Point-Free", "Functional programming in Swift"),
        ]

        for (url, title, desc) in samples {
            _ = BookmarkEntity.makeNew(url: url, title: title, description: desc, in: context)
        }

        try? context.save()
        return controller
    }()
}

struct PersistenceErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: "externaldrive.badge.exclamationmark")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(AppTheme.Gradients.primary)

            Text(AppStrings.storageErrorTitle)
                .font(AppTheme.Typography.title3(weight: .bold))
                .foregroundColor(AppTheme.Colors.textPrimary)
                .multilineTextAlignment(.center)

            Text(message)
                .font(AppTheme.Typography.subheadline())
                .foregroundColor(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)

            PrimaryGradientButton(AppStrings.retry, icon: "arrow.clockwise", action: onRetry)
                .padding(.top, AppTheme.Spacing.sm)
        }
        .padding(AppTheme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.Colors.paleBackground.ignoresSafeArea())
    }
}
