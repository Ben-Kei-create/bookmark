import CoreData
import Foundation

enum BookmarkService {
    static func create(
        url: String,
        title: String,
        description: String,
        tags: [String] = [],
        in context: NSManagedObjectContext
    ) throws {
        let normalized = URLValidator.normalizeURL(url)
        guard URLValidator.isValidURL(normalized) else {
            throw BookmarkError.invalidURL
        }

        if let existing = try fetchByURL(normalized, includeArchived: true, in: context) {
            if existing.isArchived {
                existing.isArchived = false
                existing.title = resolvedTitle(title, url: normalized)
                existing.descriptionText = description
                existing.tags = tags.joined(separator: ",")
                existing.lastModified = Date()
                try save(context)
                return
            }
            throw BookmarkError.duplicateURL
        }

        let entity = BookmarkEntity.makeNew(
            url: normalized,
            title: resolvedTitle(title, url: normalized),
            description: description,
            in: context
        )
        entity.tags = tags.joined(separator: ",")
        try save(context)
    }

    static func update(
        _ entity: BookmarkEntity,
        url: String,
        title: String,
        description: String,
        tags: [String] = [],
        in context: NSManagedObjectContext
    ) throws {
        let normalized = URLValidator.normalizeURL(url)
        guard URLValidator.isValidURL(normalized) else {
            throw BookmarkError.invalidURL
        }

        if let existing = try fetchByURL(normalized, includeArchived: false, in: context),
           existing.objectID != entity.objectID {
            throw BookmarkError.duplicateURL
        }

        entity.url = normalized
        entity.title = resolvedTitle(title, url: normalized)
        entity.descriptionText = description
        entity.tags = tags.joined(separator: ",")
        entity.lastModified = Date()
        try save(context)
    }

    static func delete(_ entity: BookmarkEntity, in context: NSManagedObjectContext) throws {
        try entity.softDelete(in: context)
    }

    static func save(_ context: NSManagedObjectContext) throws {
        guard context.hasChanges else { return }
        try context.save()
    }

    private static func resolvedTitle(_ title: String, url: String) -> String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? URLValidator.extractDomain(from: url) : trimmed
    }

    private static func fetchByURL(
        _ url: String,
        includeArchived: Bool,
        in context: NSManagedObjectContext
    ) throws -> BookmarkEntity? {
        let request = BookmarkEntity.fetchRequest()
        if includeArchived {
            request.predicate = NSPredicate(format: "url == %@", url)
        } else {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
                NSPredicate(format: "url == %@", url),
                NSPredicate(format: "isArchived == false")
            ])
        }
        request.fetchLimit = 1
        return try context.fetch(request).first
    }
}

enum BookmarkError: LocalizedError {
    case duplicateURL
    case notFound
    case invalidURL
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .duplicateURL: return AppStrings.duplicateURL
        case .notFound: return AppStrings.isJapanese ? "ブックマークが見つかりません" : "Bookmark not found"
        case .invalidURL: return AppStrings.validURLRequired
        case .saveFailed: return AppStrings.isJapanese ? "保存に失敗しました" : "Could not save the bookmark"
        }
    }
}
