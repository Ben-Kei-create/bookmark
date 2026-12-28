import Foundation

struct Constants {
    struct App {
        static let name = "BookMaker"
        static let version = "1.0.0"
        static let minimumIOSVersion = "17.0"
    }

    struct UI {
        static let cornerRadius: CGFloat = 16
        static let spacing: CGFloat = 16
        static let padding: CGFloat = 16
    }

    struct URLs {
        static let supportPage = "https://www.givetex.org/apps/bookmaker/support"
        static let supportEmail = "contact@givetex.org"
        static let privacyPolicy = "https://www.givetex.org/apps/bookmaker/privacy"
        static let marketingPage = "https://www.givetex.org/apps/bookmaker/"
        static let termsOfService = "https://www.givetex.org/apps/bookmaker/"
    }

    struct Bookmarks {
        static let maxTitleLength = 200
        static let maxDescriptionLength = 500
        static let maxTags = 10
    }
}
