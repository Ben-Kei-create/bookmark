import Foundation

struct AppStrings {
    static var preferredDefaultLanguage: String {
        Locale.current.language.languageCode?.identifier == "ja" ? "ja" : "en"
    }

    static var appLanguage: String {
        UserDefaults.standard.string(forKey: "appLanguage") ?? preferredDefaultLanguage
    }

    static var isJapanese: Bool { appLanguage == "ja" }

    // MARK: - App
    static var appName: String { "BookMaker" }
    static var appSubtitle: String { isJapanese ? "端末の中だけで整う、プライベートなブックマーク" : "A private bookmark manager that stays on your device" }

    // MARK: - Tabs
    static var bookmarks: String { isJapanese ? "ブックマーク" : "Bookmarks" }
    static var settings: String { isJapanese ? "設定" : "Settings" }

    // MARK: - Bookmark List
    static var searchPlaceholder: String { isJapanese ? "タイトル・URL・タグで検索" : "Search title, URL, or tags" }
    static var noBookmarks: String { isJapanese ? "ブックマークなし" : "No Bookmarks" }
    static var noBookmarksDescription: String {
        isJapanese ? "お気に入りのサイトを保存して、すぐに開けるようにしましょう。" : "Save your favorite sites so you can open them anytime."
    }
    static var addYourFirstBookmark: String { isJapanese ? "最初のブックマークを追加" : "Add Your First Bookmark" }
    static var today: String { isJapanese ? "今日" : "Today" }
    static var yesterday: String { isJapanese ? "昨日" : "Yesterday" }
    static var earlier: String { isJapanese ? "以前" : "Earlier" }
    static var all: String { isJapanese ? "すべて" : "All" }
    static var favorites: String { isJapanese ? "お気に入り" : "Favorites" }
    static var noSearchResults: String { isJapanese ? "一致するブックマークがありません" : "No matching bookmarks" }
    static var noSearchResultsHint: String { isJapanese ? "別のキーワードで試すか、検索をクリアしてください。" : "Try another keyword, or clear the search." }
    static var noFavorites: String { isJapanese ? "お気に入りはまだありません" : "No favorites yet" }
    static var noFavoritesHint: String { isJapanese ? "カードの星をタップすると、ここからすぐ開けます。" : "Tap the star on a card to keep it here for quick access." }
    static var clearSearch: String { isJapanese ? "検索をクリア" : "Clear Search" }
    static var showAll: String { isJapanese ? "すべて表示" : "Show All" }
    static var open: String { isJapanese ? "開く" : "Open" }
    static var copy: String { isJapanese ? "コピー" : "Copy" }
    static var favorite: String { isJapanese ? "お気に入り" : "Favorite" }
    static var unfavorite: String { isJapanese ? "お気に入りを解除" : "Remove Favorite" }
    static var bookmarkCount: String { isJapanese ? "件" : "" }

    // MARK: - Bookmark Form
    static var newBookmark: String { isJapanese ? "新しいブックマーク" : "New Bookmark" }
    static var editBookmark: String { isJapanese ? "ブックマークを編集" : "Edit Bookmark" }
    static var addNewBookmark: String { isJapanese ? "新しいブックマークを追加" : "Add New Bookmark" }
    static var cancel: String { isJapanese ? "キャンセル" : "Cancel" }
    static var save: String { isJapanese ? "保存" : "Save" }
    static var websiteURL: String { isJapanese ? "ウェブサイトのURL" : "Website URL" }
    static var title: String { isJapanese ? "タイトル" : "Title" }
    static var titlePlaceholder: String { isJapanese ? "ウェブサイト名（省略可）" : "Website name (optional)" }
    static var leaveBlankForAutoFill: String {
        isJapanese ? "空欄ならサイト名を自動で入れます。入力後にページ名の取得も試みます。" : "Leave blank to use the site name. We’ll also try to fetch the page title."
    }
    static var notes: String { isJapanese ? "メモ" : "Notes" }
    static var notesPlaceholder: String { isJapanese ? "あとで見返すためのメモ（省略可）" : "Notes for later (optional)" }
    static var visibleWithoutOpening: String {
        isJapanese ? "リンクを開かずに一覧へ表示されます" : "Shown in the list without opening the link"
    }
    static var done: String { isJapanese ? "完了" : "Done" }
    static var paste: String { isJapanese ? "貼り付け" : "Paste" }
    static var pasteFailed: String { isJapanese ? "クリップボードに有効なURLがありません" : "Clipboard does not contain a valid URL" }
    static var validURLRequired: String { isJapanese ? "有効なURLを入力してください（例: apple.com）" : "Enter a valid URL (e.g. apple.com)" }
    static var duplicateURL: String { isJapanese ? "このURLは既に保存されています" : "This URL is already bookmarked" }
    static var urlLooksGood: String { isJapanese ? "このURLで保存できます" : "This URL looks good" }
    static var tagsLabel: String { isJapanese ? "タグ" : "Tags" }
    static var errorTitle: String { isJapanese ? "保存できませんでした" : "Couldn’t Save" }
    static var ok: String { "OK" }

    // MARK: - Bookmark Detail
    static var openInSafari: String { isJapanese ? "Safariで開く" : "Open in Safari" }
    static var openInApp: String { isJapanese ? "アプリ内で開く" : "Open In-App" }
    static var copyURL: String { isJapanese ? "URLをコピー" : "Copy URL" }
    static var copied: String { isJapanese ? "コピーしました" : "Copied" }
    static var share: String { isJapanese ? "共有" : "Share" }
    static var edit: String { isJapanese ? "編集" : "Edit" }
    static var delete: String { isJapanese ? "削除" : "Delete" }
    static var deleteBookmark: String { isJapanese ? "ブックマークを削除しますか？" : "Delete Bookmark?" }
    static var willBeRemoved: String { isJapanese ? "は削除されます。" : " will be removed." }
    static var added: String { isJapanese ? "追加日時" : "Added" }
    static var edited: String { isJapanese ? "編集日時" : "Edited" }
    static var lastVisited: String { isJapanese ? "最終閲覧" : "Last visited" }
    static var fullURL: String { isJapanese ? "URL" : "URL" }

    // MARK: - Settings
    static var preferences: String { isJapanese ? "設定" : "Preferences" }
    static var defaultSort: String { isJapanese ? "デフォルトの並び順" : "Default Sort" }
    static var displayStyle: String { isJapanese ? "表示スタイル" : "Display Style" }
    static var listStyle: String { isJapanese ? "リスト" : "List" }
    static var gridStyle: String { isJapanese ? "グリッド" : "Grid" }
    static var languageLabel: String { isJapanese ? "言語" : "Language" }
    static var english: String { "English" }
    static var japanese: String { "日本語" }
    static var about: String { isJapanese ? "このアプリについて" : "About" }
    static var version: String { isJapanese ? "バージョン" : "Version" }
    static var contactSupport: String { isJapanese ? "サポート" : "Support" }
    static var generalSection: String { isJapanese ? "一般" : "General" }
    static var appearanceSection: String { isJapanese ? "外観" : "Appearance" }
    static var appearanceModeLabel: String { isJapanese ? "外観モード" : "Appearance Mode" }
    static var systemMode: String { isJapanese ? "自動" : "Auto" }
    static var lightMode: String { isJapanese ? "ライト" : "Light" }
    static var darkModeOption: String { isJapanese ? "ダーク" : "Dark" }
    static var dataSection: String { isJapanese ? "データ" : "Data" }
    static var openLinksIn: String { isJapanese ? "リンクの開き方" : "Open Links In" }
    static var safariOption: String { "Safari" }
    static var inAppBrowserOption: String { isJapanese ? "アプリ内ブラウザ" : "In-App Browser" }
    static var exportBookmarks: String { isJapanese ? "JSONで書き出す" : "Export Bookmarks" }
    static var clearAllBookmarks: String { isJapanese ? "すべて削除" : "Clear All Bookmarks" }
    static var clearAllConfirmTitle: String { isJapanese ? "本当に削除しますか？" : "Clear All Bookmarks?" }
    static var clearAllConfirmMessage: String { isJapanese ? "すべてのブックマークが完全に削除されます。この操作は取り消せません。" : "This will permanently delete all bookmarks and cannot be undone." }
    static var privacyPolicy: String { isJapanese ? "プライバシーポリシー" : "Privacy Policy" }
    static var localStorageNote: String { isJapanese ? "データはこの端末にだけ保存されます" : "Bookmarks stay on this device" }

    // MARK: - Empty State
    static var emptyHeadline1: String { isJapanese ? "あとで読むを、" : "Save it now," }
    static var emptyHeadline2: String { isJapanese ? "きちんと手元に。" : "open it anytime." }
    static var emptyDescription: String {
        isJapanese
            ? "URL・タイトル・メモをまとめて保存。検索や並べ替えですぐ見つかり、Safariですぐ開けます。データは端末の中だけに残ります。"
            : "Save URLs with titles and notes, find them with search and sort, and open them in Safari. Everything stays privately on your device."
    }

    // MARK: - Privacy & Form
    static var privateSecure: String { isJapanese ? "プライベート・セキュア" : "Private & Secure" }
    static var bookmarksStayOnDevice: String {
        isJapanese ? "ブックマークは端末内に保存され、アカウント登録は不要です。" : "Bookmarks stay on your device. No account is required."
    }
    static var addTags: String { isJapanese ? "タグを追加…" : "Add tags…" }
    static var add: String { isJapanese ? "追加" : "Add" }
    static var pressReturnToSaveTag: String {
        isJapanese ? "改行または追加でタグを保存します" : "Press return or tap Add to save a tag."
    }
    static var tagLimitReached: String {
        isJapanese ? "タグは最大10個まで追加できます" : "Maximum 10 tags reached"
    }

    // MARK: - Sort Options
    static var newestFirst: String { isJapanese ? "新しい順" : "Newest First" }
    static var oldestFirst: String { isJapanese ? "古い順" : "Oldest First" }
    static var alphabetical: String { isJapanese ? "名前順" : "A–Z" }
    static var lastModified: String { isJapanese ? "最近編集した順" : "Last Modified" }

    // MARK: - Persistence
    static var storageErrorTitle: String { isJapanese ? "データを読み込めませんでした" : "Couldn’t Load Bookmarks" }
    static var storageErrorMessage: String {
        isJapanese
            ? "端末内の保存領域を開けませんでした。アプリを再起動しても直らない場合は、サポートへご連絡ください。"
            : "The on-device store could not be opened. If restarting the app does not help, please contact support."
    }
    static var retry: String { isJapanese ? "再試行" : "Try Again" }
}
