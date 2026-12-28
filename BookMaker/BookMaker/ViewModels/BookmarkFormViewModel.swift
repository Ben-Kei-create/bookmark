import CoreData
import Combine
import Foundation

@MainActor
class BookmarkFormViewModel: ObservableObject {
    @Published var url = ""
    @Published var title = ""
    @Published var description = "" {
        didSet {
            if description.count > maxDescriptionLength {
                description = String(description.prefix(maxDescriptionLength))
            }
        }
    }
    @Published var urlError: String?
    @Published var pasteMessage: String?
    @Published var isSaving = false
    @Published var isFetchingTitle = false
    @Published var saveError: String?
    @Published var tags: [String] = []
    @Published var tagInput = ""

    let editingEntity: BookmarkEntity?
    let maxTags = Constants.Bookmarks.maxTags
    let maxDescriptionLength = Constants.Bookmarks.maxDescriptionLength

    var descriptionRemaining: Int { maxDescriptionLength - description.count }
    var isTagLimitReached: Bool { tags.count >= maxTags }
    var showsValidURLHint: Bool {
        !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && urlError == nil && URLValidator.isValidURL(url)
    }

    init(editing entity: BookmarkEntity? = nil) {
        self.editingEntity = entity
        if let entity = entity {
            url = entity.url
            title = entity.title
            description = entity.descriptionText
            tags = entity.tagList
        }
    }

    func addTag() {
        let trimmed = tagInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !tags.contains(trimmed), tags.count < maxTags else {
            tagInput = ""
            return
        }
        tags.append(trimmed)
        tagInput = ""
        Haptics.light()
    }

    func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
        Haptics.light()
    }

    var isFormValid: Bool {
        URLValidator.isValidURL(url) && urlError == nil
    }

    var titlePlaceholder: String {
        guard url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
              URLValidator.isValidURL(url) else { return AppStrings.titlePlaceholder }
        let domain = URLValidator.extractDomain(from: URLValidator.normalizeURL(url))
        return domain.isEmpty ? AppStrings.titlePlaceholder : domain
    }

    func validateURL(in context: NSManagedObjectContext? = nil) {
        pasteMessage = nil
        let trimmed = URLValidator.sanitizedInput(url)
        guard !trimmed.isEmpty else {
            urlError = nil
            return
        }
        guard URLValidator.isValidURL(trimmed) else {
            urlError = AppStrings.validURLRequired
            return
        }
        guard let context else {
            urlError = nil
            return
        }
        let normalized = URLValidator.normalizeURL(trimmed)
        let request = BookmarkEntity.fetchRequest()
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "url == %@", normalized),
            NSPredicate(format: "isArchived == false")
        ])
        request.fetchLimit = 1
        if let existing = try? context.fetch(request).first {
            if editingEntity == nil || existing.objectID != editingEntity!.objectID {
                urlError = AppStrings.duplicateURL
                return
            }
        }
        urlError = nil
    }

    func save(in context: NSManagedObjectContext) async throws {
        validateURL(in: context)
        guard isFormValid else {
            throw BookmarkError.invalidURL
        }

        isSaving = true
        defer { isSaving = false }

        if let entity = editingEntity {
            try BookmarkService.update(
                entity,
                url: url,
                title: title,
                description: description,
                tags: tags,
                in: context
            )
        } else {
            try BookmarkService.create(
                url: url,
                title: title,
                description: description,
                tags: tags,
                in: context
            )
        }
    }

    func pasteFromClipboard(in context: NSManagedObjectContext) {
        guard let pasted = ClipboardService.getFromClipboard() else {
            pasteMessage = AppStrings.pasteFailed
            Haptics.warning()
            return
        }
        let cleaned = URLValidator.sanitizedInput(pasted)
        guard URLValidator.isValidURL(cleaned) else {
            pasteMessage = AppStrings.pasteFailed
            Haptics.warning()
            return
        }
        url = cleaned
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            title = URLValidator.extractDomain(from: URLValidator.normalizeURL(cleaned))
        }
        validateURL(in: context)
        Haptics.success()
        Task { await fetchPageTitle() }
    }

    func fetchPageTitle() async {
        guard URLValidator.isValidURL(url), title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !isFetchingTitle else { return }
        let normalized = URLValidator.normalizeURL(url)
        guard let fetchURL = URL(string: normalized) else { return }

        isFetchingTitle = true
        defer { isFetchingTitle = false }

        var request = URLRequest(url: fetchURL)
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 6

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse,
              (200..<400).contains(http.statusCode),
              let html = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1),
              let range = html.range(of: "(?i)<title[^>]*>([^<]+)</title>", options: .regularExpression)
        else { return }

        let extracted = String(html[range])
            .replacingOccurrences(of: "(?i)<title[^>]*>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "(?i)</title>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !extracted.isEmpty, title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        title = String(extracted.prefix(Constants.Bookmarks.maxTitleLength))
    }
}
