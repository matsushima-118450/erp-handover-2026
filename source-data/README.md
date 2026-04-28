# source-data

このフォルダは、引き継ぎ資料の元データ（バイナリ・テキスト形式）を管理する領域です。

## 保持ファイル形式

- PDF ファイル（スキャン済み）
- Word ドキュメント (.docx)
- Excel スプレッドシート (.xlsx, .xls)
- PowerPoint プレゼンテーション (.pptx, .ppt)
- テキストファイル (.txt)

## GitHub管理方針

このフォルダは `.gitignore` で GitHub管理から外されています。
ローカル開発・バックアップ用の保持領域として機能します。

## 配置ルール

- 元の文件名を維持する
- 変更・更新があった場合は、docs/handover-2026/ 配下の Markdown版も連動更新

## SharePoint連携

本来、これらのバイナリファイルは SharePoint に保管予定です。
GitHub は Markdown化後の成果物（テキスト・構造化形式）のみを管理します。
