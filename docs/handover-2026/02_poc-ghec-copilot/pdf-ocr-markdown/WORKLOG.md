# PoC 作業ログ: PDF OCR Markdown 変換ツール

| 項目 | 内容 |
|---|---|
| 作業日 | 2026-04-28 |
| 担当者 | matsushima |
| PoC区分 | GitHub Copilot 活用 / ドキュメント整備自動化 |
| 関連資料 | SPEC.md, scripts/pdf_to_markdown.sh |

---

## 背景・動機

退職に伴う引き継ぎ資料整備の一環として、過去プロジェクト資料（PDF）をGitHub上で閲覧・管理可能な形式（Markdown）に変換する作業が発生した。  
本作業自体を「GitHub Copilot を活用したドキュメント整備自動化 PoC」として位置付け、再現性のある形でプログラムと手順を残す。

---

## 実施内容

### Step 1: 環境調査
- ワークスペース（Ubuntu 24.04 / GitHub Codespaces）にて利用可能なPDF変換コマンドを確認
- `pdftotext`, `pdftoppm` は未導入 → `poppler-utils` のインストールが必要と判断

### Step 2: 依存パッケージ導入
```bash
sudo apt-get install -y poppler-utils tesseract-ocr tesseract-ocr-jpn
```
- poppler-utils: 24.02.0-1ubuntu9.8
- tesseract-ocr: 5.3.4-1build5
- tesseract-ocr-jpn: 1:4.1.0-2

### Step 3: PDFの性質確認
- 対象3件はすべて Canon iPR C165 スキャナ出力（PDF v1.4）
- `pdfinfo` でページ数確認: 52 + 42 + 37 = 131 ページ
- `pdftotext` で十分なテキスト抽出済み（埋め込みテキストレイヤーあり）
- 一部文字化け（スキャン由来）が残るためOCR補正版も並行作成

### Step 4: 標準抽出（pdftotext）
- 3件のPDFをテキスト抽出し、Markdownとして保存
- 出力先: `docs/handover-2026/04_sources/pdf-text-md/`

### Step 5: OCR版生成（pdftoppm + Tesseract）
- pdftoppm で 200DPI の PNG に変換後、ページごとに Tesseract で OCR
- シェルスクリプト内ループの stdin 競合バグに遭遇 → `< <(...)` のプロセス置換で解消
- 131ページ分の処理のため非同期実行（所要時間: 30〜60分見込み）
- 出力先: `docs/handover-2026/04_sources/pdf-text-md-ocr/`

### Step 6: スクリプト汎用化
- 初回実装（`run_ocr_extract.sh`）を汎用版（`pdf_to_markdown.sh`）に整理
- 引数・環境変数対応、依存チェック、比較サマリー生成を追加
- 再利用可能な形でPoC資産として本フォルダに保管

---

## 遭遇した課題と対処

| # | 課題 | 対処 |
|---|---|---|
| 1 | 同期実行タイムアウト | async/send_to_terminal で回避 |
| 2 | `while read` 二重ループで stdin 競合 | `< <(...)` プロセス置換に変更 |
| 3 | `set -e` + スクリプト貼付での heredoc 誤動作 | スクリプトをファイルとして作成してから実行に変更 |
| 4 | 300DPI で処理が遅すぎた | 200DPI に変更してトレードオフ最適化 |

---

## 成果物

| ファイル | 内容 |
|---|---|
| `scripts/pdf_to_markdown.sh` | 汎用化されたPDF→Markdown変換スクリプト |
| `SPEC.md` | 仕様書（目的・フロー・環境要件・制約）|
| `WORKLOG.md` | 本ファイル（作業記録） |
| `../../04_sources/pdf-text-md/` | 標準抽出版 Markdown 3件 |
| `../../04_sources/pdf-text-md-ocr/` | OCR版 Markdown 3件（生成中） |
| `../../04_sources/comparison/pdf-extraction-comparison.md` | 2方式の比較サマリー |

---

## 振り返り・知見

- `pdftotext` はスキャンPDFでも埋め込みテキストレイヤーがあれば十分機能する
- Tesseract の日本語OCRは品質が許容範囲内。縦書き資料は別途 `jpn_vert` モデルの検討が必要
- GitHub Copilot との対話でスクリプト設計・バグ修正・汎用化を効率的に進めることができた
- 引き継ぎ作業のような非定型ドキュメント整備にも Copilot が有効と確認

---

## 次アクション候補

- [ ] OCR処理完了後、比較サマリーを更新してコミット
- [ ] 並列処理対応版（`xargs -P`）に改良してページ処理時間を短縮
- [ ] Docker イメージ化で環境再現性を向上
- [ ] 縦書き文書向けに `tesseract-ocr-jpn-vert` を追加検証
