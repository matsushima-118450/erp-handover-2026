# PDF OCR Markdown 変換 PoC

スキャン型PDFを GitHub で閲覧・管理できる Markdown に変換するツールです。  
退職引き継ぎ資料整備 PoC の一環として作成しました。

## ファイル構成

```
pdf-ocr-markdown/
├── README.md              # 本ファイル
├── SPEC.md                # 仕様書（処理フロー・環境要件・制約）
├── WORKLOG.md             # 作業記録・振り返り
└── scripts/
    └── pdf_to_markdown.sh # 変換スクリプト本体
```

## クイックスタート

```bash
# 依存パッケージのインストール（初回のみ）
sudo apt-get install -y poppler-utils tesseract-ocr tesseract-ocr-jpn

# 実行（カレントディレクトリの PDF を処理）
chmod +x scripts/pdf_to_markdown.sh
./scripts/pdf_to_markdown.sh [PDF_DIR] [OUTPUT_DIR]
```

出力先に `standard/` (pdftotext版)、`ocr/` (Tesseract版)、`comparison/` (比較表) が生成されます。

## 詳細

- 仕様: [SPEC.md](SPEC.md)
- 作業ログ: [WORKLOG.md](WORKLOG.md)
- 実際の出力例: [../../04_sources/](../../04_sources/)
