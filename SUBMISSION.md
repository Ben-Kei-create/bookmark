# BookMaker（ブックマーク管理） — 申請前チェック

状態: UI/UX 品質向上と申請メタデータ整備まで完了。**この Linux 環境では Xcode ビルドをしていません。** Mac で最終確認してください。

## このブランチで入れたこと
- 本番 App Icon（1024×1024、不透明 RGB、アルファなし）を `AppIcon.appiconset` に配置
- カードの文字組み・余白・空状態・ばねアニメーション・触覚フィードバック・ダークモードのコントラストを改善
- 一覧のスワイプ削除 / スワイプで開く、長押しメニュー、詳細からの即オープンを実装
- URL 検証、重複防止、編集時の URL 更新、クリップボード貼り付けの失敗表示を強化
- 保存失敗時にクラッシュせず再試行できる永続化
- デプロイターゲットを iOS 17.0 に変更
- PrivacyInfo に UserDefaults `CA92.1` と File Timestamp `C617.1` を追加
- サポート / プライバシーを GiveTex の公開 URL に接続
- `AppStore_Metadata.md` を追加

## 広告
広告は使っていません。AdMob / ATT / SKAdNetwork の設定は不要です。差し替えるテスト広告 ID もありません。

## Xcodeでのビルド手順
1. `git fetch && git checkout cursor/app-store-quality-up-0153`（PR マージ後は対象ブランチへ）
2. `open BookMaker/BookMaker.xcodeproj`
3. Signing & Capabilities で Team `7R927F3U4V` を確認
4. 実機またはシミュレータで起動し、次を確認
   - 追加・編集・削除・検索・並べ替え・お気に入り
   - リストのスワイプ削除、スワイプで開く、長押しメニュー
   - Safari / アプリ内ブラウザ、コピー、共有
   - 再起動後もデータが残るか
   - 設定のサポート / プライバシーポリシーが GiveTex のページを開くか
   - ライト / ダーク、日本語 / English
   - iPad 表示（iPad 対応のためスクリーンショットも必要）
5. Product > Archive → Distribute（バージョン 1.0 / ビルド 1、Bundle ID `com.fumiakiMogi777.BookMaker`）
6. App Store Connect に `AppStore_Metadata.md` の文言を転記

## 本人の作業として残っているもの
- Mac でのビルド、実機確認、Archive、スクリーンショット撮影
- App Store Connect への登録とメタデータ入力
- 共有シート拡張（`BookMakerShareExtension`）はコードだけあり、1.0 のターゲットには含まれていません。出すなら File > New > Target > Share Extension で追加し、App Groups を有効化。出さないならこのままで申請可
- 同じアプリの古いソース（`Bookmark` フォルダ）は申請対象ではありません
