# BookMaker — App Store 申請メタデータ

バージョン: 1.0（ビルド 1）  
Bundle ID: `com.fumiakiMogi777.BookMaker`  
SKU 案: `bookmaker-ios-1`  
プライマリ言語: 日本語  
カテゴリ: 仕事効率化（Productivity）  
価格: 無料  
広告: なし  
App 内課金: なし  
対応: iPhone / iPad、iOS 17.0 以降  

---

## 1. 日本語メタデータ

### 名前（30文字以内）
BookMaker

### サブタイトル（30文字以内）
あとで読むリンクを、端末内で整理

### キーワード（100文字以内・カンマ区切り）
ブックマーク,リンク,URL,保存,整理,検索,メモ,タグ,お気に入り,Safari,あとで読む,仕事効率化

### プロモーションテキスト（170文字以内）
URL・タイトル・メモをまとめて保存。検索、並べ替え、お気に入り、Safariでの即オープンまで、アカウントなしで使えます。データは端末の中だけに残ります。

### 説明文

BookMaker は、あとで読みたいページをきちんと残しておくためのブックマークアプリです。ブラウザのブックマークだけでは埋もれがちなリンクを、タイトル・メモ・タグつきで整理し、必要なときにすぐ開けます。

■ こんな人向け
・調べものや仕事の資料リンクを、あとから見返したい
・「あとで読む」が増えて、どこに保存したか分からなくなりやすい
・アカウント登録なしで、端末の中だけで管理したい

■ できること
・URL、タイトル、メモ、タグをまとめて保存
・タイトル / URL / メモ / タグを横断して検索
・新しい順、古い順、名前順、最近編集した順で並べ替え
・お気に入りだけを絞り込んで、よく使うリンクへすぐアクセス
・リスト表示とグリッド表示を切り替え
・Safari またはアプリ内ブラウザで開く
・URL のコピーと共有
・JSON での書き出し
・ライト / ダーク / 自動の外観切り替え
・日本語 / English の表示切り替え

■ 保存のしかた
ブックマークは iPhone / iPad の中に保存されます。会員登録やログインはありません。開発者のサーバーへブックマークを送る機能はありません。

■ ほかのブックマークアプリとの違い
BookMaker は「集める」より「あとで迷わず開く」ことに寄せています。保存時に URL を確認し、重複を防ぎ、一覧からスワイプや長押しですぐ開けます。広告もアカウントもなく、仕事効率化のための静かな道具として使えます。

サポート: https://www.givetex.org/apps/bookmaker/support  
プライバシーポリシー: https://www.givetex.org/apps/bookmaker/privacy

### サポート URL
https://www.givetex.org/apps/bookmaker/support

### マーケティング URL
https://www.givetex.org/apps/bookmaker/

### プライバシーポリシー URL
https://www.givetex.org/apps/bookmaker/privacy

### 著作権
2026 GiveTex

---

## 2. English metadata（任意・副言語）

### Name
BookMaker

### Subtitle
Private bookmarks, kept on device

### Keywords
bookmark,link,url,save,organize,search,notes,tags,favorites,safari,readlater,productivity

### Promotional Text
Save URLs with titles and notes, then search, sort, favorite, and open them in Safari. No account required. Your bookmarks stay on your device.

### Description

BookMaker is a focused bookmark manager for pages you want to keep. Save a URL with a title, notes, and tags, then find it later with search and sort.

What you can do
- Save URL, title, notes, and tags
- Search across title, URL, notes, and tags
- Sort by newest, oldest, name, or last edited
- Filter favorites for quick access
- Switch between list and grid layouts
- Open links in Safari or an in-app browser
- Copy and share URLs
- Export bookmarks as JSON
- Light, Dark, and Auto appearance
- Japanese and English interface

Bookmarks are stored on your iPhone or iPad. There is no account, no login, and no developer server that receives your bookmarks.

Support: https://www.givetex.org/apps/bookmaker/support  
Privacy Policy: https://www.givetex.org/apps/bookmaker/privacy

---

## 3. App Privacy チェックリスト

App Store Connect の「App のプライバシー」では、次の回答を想定しています。

| 項目 | 回答 |
| --- | --- |
| データの収集 | いいえ。デベロッパはこの App からデータを収集しません |
| トラッキング | いいえ |
| 広告 | なし（AdMob / ATT / SKAdNetwork は未使用） |
| アカウント | なし |
| 位置情報・連絡先・写真・マイク | 未使用 |
| 第三者 SDK | なし |

補足（審査メモにも記載）:
- 設定値は端末内の UserDefaults に保存します。
- ブックマーク本体は端末内の Core Data に保存します。
- 一覧のサイトアイコン表示のため、Google の公開 favicon サービスへドメイン名を問い合わせることがあります。
- タイトル未入力のとき、保存しようとしているページの HTML から `<title>` を取得することがあります。これは利用者が入力した URL へのアクセスであり、開発者サーバーへの送信ではありません。
- リンクを開くと Safari またはアプリ内ブラウザ（SFSafariViewController）へ移動します。

Privacy Manifest (`PrivacyInfo.xcprivacy`):
- NSPrivacyTracking = false
- 収集データ型 = なし
- Required Reason API:
  - UserDefaults `CA92.1`（アプリ自身の設定の読み書き）
  - File Timestamp `C617.1`（アプリコンテナ内の Core Data ストア）

暗号化: `ITSAppUsesNonExemptEncryption = NO`（独自の非標準暗号は未使用。HTTPS のみ）

---

## 4. App Review メモ（審査担当向け）

```
BookMaker is a local bookmark manager. No login is required.

How to review:
1. Launch the app. The first screen is empty until a bookmark is added.
2. Tap the add button, paste or type a URL such as apple.com, and save.
3. Open the saved item, then use Open / Copy / Share.
4. Search, sort, favorite, and switch list/grid in Settings.
5. Settings > Support and Privacy Policy open:
   https://www.givetex.org/apps/bookmaker/support
   https://www.givetex.org/apps/bookmaker/privacy

Data handling:
- Bookmarks stay in on-device Core Data.
- No ads, no analytics SDK, no account, no tracking.
- Optional favicon images may be requested from Google's public favicon service.
- If the title is left blank, the app may fetch the page title from the URL the user entered.

The Share Extension sources are in the repository but are not part of the 1.0 target. Version 1.0 is the main app only.
```

日本語メモ:

```
BookMaker は端末内だけで動くブックマークアプリです。ログインは不要です。

確認手順:
1. 起動直後は空の状態です。
2. 追加ボタンから apple.com などの URL を保存します。
3. 保存した項目を開き、開く / コピー / 共有を確認します。
4. 検索、並べ替え、お気に入り、設定のリスト/グリッド切替を確認します。
5. 設定のサポートとプライバシーポリシーは次の公開ページを開きます。
   https://www.givetex.org/apps/bookmaker/support
   https://www.givetex.org/apps/bookmaker/privacy

データ:
- ブックマークは端末内の Core Data に保存します。
- 広告、解析 SDK、アカウント、トラッキングはありません。
- 一覧のアイコン表示のため、Google の公開 favicon サービスへドメイン名を問い合わせることがあります。
- タイトル未入力時、利用者が入力した URL からページタイトルを取得することがあります。

共有シート拡張のソースはリポジトリにありますが、1.0 のターゲットには含めていません。
```

---

## 5. スクリーンショット方針

iPad 対応（`TARGETED_DEVICE_FAMILY = 1,2`）のため、iPhone と iPad の両方を用意します。

推奨カット:
1. 空の状態（初回）
2. リスト一覧（検索・お気に入り）
3. グリッド一覧
4. 追加フォーム（URL 検証が見える状態）
5. 詳細画面（開く / コピー / 共有）
6. 設定（サポートとプライバシーポリシー）

実機またはシミュレータで撮影してください。この Linux 環境では iOS シミュレータを起動できません。

---

## 6. 年齢制限・コンプライアンス

- 年齢制限: 4+
- ユーザー生成コンテンツの公開機能: なし（端末内の個人メモのみ）
-  unrestricted Web access: ユーザーが保存した URL を開くだけ。アプリ内ブラウザあり
- 輸出コンプライアンス: 標準の HTTPS のみ。独自暗号なし

---

## 7. 広告 / ATT / SKAdNetwork

このアプリは広告を表示しません。

- AdMob: 未使用
- App Tracking Transparency: 未使用
- SKAdNetworkItems: 未設定（不要）
- 差し替えが必要なテスト広告 ID: **なし**
