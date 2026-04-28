# PDF → Markdown 変換ツール 仕様書

| 項目 | 内容 |
|---|---|
| PoC名称 | PDF OCR Markdown 変換ツール |
| 作成日 | 2026-04-28 |
| 作成者 | matsushima |
| PoC区分 | GitHub Copilot 活用 / ドキュメント整備自動化 |
| 位置付け | 退職引き継ぎPoC 作業記録 |

---

## 1. 目的

スキャン型PDFや埋め込みテキスト付きPDFから、GitHub上で閲覧・管理可能なMarkdownファイルを生成する。  
引き継ぎ資料の整備作業を自動化し、再現性のある形で残す。

---

## 2. 対象PDF

| ファイル名 | ページ数 | 備考 |
|---|---:|---|
| 20260424083229.pdf | 52 | Canon iPR C165 スキャン（PDF v1.4） |
| 20260424084144.pdf | 42 | 同上 |
| 20260424084257.pdf | 37 | 同上 |

---

## 3. 処理フロー

```
PDF
 ├─[pdftotext]──────────────────→ standard/.txt → standard/.md
 └─[pdftoppm → PNG列] → [Tesseract OCR] → ocr/.txt → ocr/.md
                                               ↓
                                     comparison/comparison.md
```

### 3.1 埋め込みテキスト抽出（標準版）
- ツール: `pdftotext` (Poppler 24.02.0)
- オプション: `-layout`（レイアウト保持）
- 特性: 高速・確実。PDFに埋め込まれたテキストをそのまま取得
- 弱点: スキャンPDFの文字化け（文字コード不正）はそのまま残る

### 3.2 OCR 版
- ツール: `pdftoppm` (Poppler) + `tesseract-ocr 5.3.4`
- 言語モデル: `jpn+eng`（日本語＋英語混在対応）
- DPI: 200（精度と処理速度のバランス）
- PSM: 6（単一ブロックとみなして処理）
- 特性: 画像からの再認識により文字化け箇所を補完できる場合がある
- 弱点: ページ数が多いと処理時間が長い（131ページで30〜60分）

---

## 4. 環境要件

| パッケージ | バージョン | インストール方法 |
|---|---|---|
| poppler-utils | 24.02.0 | `sudo apt-get install -y poppler-utils` |
| tesseract-ocr | 5.3.4 | `sudo apt-get install -y tesseract-ocr` |
| tesseract-ocr-jpn | 4.1.0 | `sudo apt-get install -y tesseract-ocr-jpn` |

OS: Ubuntu 24.04 LTS

---

## 5. スクリプト仕様

### 5.1 ファイル

| パス | 内容 |
|---|---|
| `scripts/pdf_to_markdown.sh` | メインスクリプト（標準抽出 + OCR + 比較サマリー生成） |

### 5.2 引数

```bash
./pdf_to_markdown.sh [PDF_DIR] [OUTPUT_DIR]
```

| 引数 | 説明 | デフォルト |
|---|---|---|
| `PDF_DIR` | PDFが置かれたディレクトリ | カレントディレクトリ |
| `OUTPUT_DIR` | 出力先ルートディレクトリ | `./pdf-output` |

### 5.3 環境変数（オプション）

| 変数 | 説明 | デフォルト |
|---|---|---|
| `OCR_DPI` | pdftoppm の解像度 | `200` |
| `OCR_LANG` | Tesseract の言語 | `jpn+eng` |
| `OCR_PSM` | Tesseract のページセグメンテーションモード | `6` |

### 5.4 出力構造

```
OUTPUT_DIR/
├── standard/
│   ├── BASENAME.txt     # 埋め込みテキスト（生テキスト）
│   └── BASENAME.md      # Markdown（ヘッダー + テキスト）
├── ocr/
│   ├── BASENAME.txt     # OCR テキスト（生テキスト）
│   └── BASENAME.md      # Markdown（ヘッダー + OCR テキスト）
└── comparison/
    └── comparison.md    # 2方式の比較サマリー表
```

---

## 6. 実行例

```bash
# 基本実行（カレントディレクトリのPDFを処理）
./scripts/pdf_to_markdown.sh

# PDF ディレクトリと出力ディレクトリを指定
./scripts/pdf_to_markdown.sh /path/to/pdfs /path/to/output

# OCR DPI を下げて高速化
OCR_DPI=150 ./scripts/pdf_to_markdown.sh /path/to/pdfs /path/to/output
```

---

## 7. 制約・既知の課題

| # | 内容 | 優先度 |
|---|---|---|
| 1 | 131ページ処理で30〜60分かかる（CPU依存） | 中 |
| 2 | スキャン品質が低いとOCR精度が下がる | 低 |
| 3 | 縦書き文書はTesseractでの認識精度が低い | 低 |
| 4 | 現バージョンは並列処理未対応 | 中（改善余地あり） |

---

## 8. 今後の改善案

- `xargs -P` や `GNU parallel` による並列ページ処理
- `tesseract-ocr-jpn-vert` を追加しての縦書き対応
- Docker イメージ化による環境再現性の向上
- Python ラッパーによる GUI または進捗バー対応

---

## 9. 参照

- 実際の出力先: `../../04_sources/pdf-text-md/` (標準版) / `../../04_sources/pdf-text-md-ocr/` (OCR版)
- 比較サマリー: `../../04_sources/comparison/pdf-extraction-comparison.md`
