# BookMaker（ブックマーク管理） — 申請前チェック

状態: 申請直前の準備まで（2026-12-24, Claude）。**このブランチはまだXcodeでビルドしていません。**

## このブランチで直したこと
- PrivacyInfo.xcprivacy を追加（同期フォルダなので自動で取り込まれます）
- 表示名・カテゴリ（仕事効率化）・暗号化申告 NO を追加
- Swiftのコードは変更していません

## Xcodeでのビルド手順
1. `git clone https://github.com/Ben-Kei-create/bookmark.git && cd bookmark && git checkout claude/submission-prep`（既にあるなら `git fetch && git checkout claude/submission-prep`）
2. Xcodeで直接開けます（XcodeGen不要）
3. `open BookMaker/BookMaker.xcodeproj` → 実機かシミュレータで起動確認
4. 確認点：
- ブックマークの追加・編集・削除・検索・並べ替え
- Safariで開く・コピー・共有
- 再起動後もデータが残るか（App Group のコンテナに保存する作りなので、Signing & Capabilities で App Groups に group.com.fumiakiMogi777.BookMaker が入っているか確認）
- iPadでの表示（iPad対応ONのため、iPadのスクリーンショットも必要）
5. Product > Archive → Distribute（バージョン 1.0 / ビルド 1、Bundle ID `com.fumiakiMogi777.BookMaker`）

## 本人の作業として残っているもの
- 共有シート拡張（BookMakerShareExtension フォルダ）はコードだけあり、プロジェクトにターゲットがありません。1.0 で出すなら File > New > Target > Share Extension で追加して中身を差し替え。出さないならこのままで申請可
- 同じアプリの古いソース（Bookmark フォルダ）は使っていません
- App Store Connect 登録・サポート/プライバシーURL（GiveTeX に /apps/bookmaker/ の案を別ブランチで用意）・スクリーンショット（iPhone/iPad）
- 似たアプリが多いジャンルなので、説明文で他との違いをはっきり書く（審査4.3対策）
