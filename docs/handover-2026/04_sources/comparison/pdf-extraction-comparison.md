# PDF Extraction Comparison

比較日: 2026-04-28

## 概要
このフォルダは、2種類の方法で抽出した PDF テキストを比較するための資料です。

| フォルダ | 方法 | 用途 |
|---|---|---|
| [../pdf-text-md/](../pdf-text-md/) | pdftotext (Poppler) — 埋め込みテキスト直接抽出 | 高速・確実。フォント埋め込みに依存 |
| [../pdf-text-md-ocr/](../pdf-text-md-ocr/) | pdftoppm (200dpi) + Tesseract (jpn+eng, psm6) | 文字化け補完用OCR。時間がかかるが可読性向上の場合あり |

## 使い方
1. 内容を確認したいPDFのベース名（例: `20260424083229`）を選ぶ。
2. 2つのフォルダの同名 `.md` ファイルを並べて読み比べる。
3. 読みにくい箇所やOCR補正が有効だった箇所を随時メモする。

## ファイル一覧

| PDF | Pages | Standard MD | OCR MD |
|---|---:|---|---|
| 20260424083229.pdf | 52 | [pdf-text-md/20260424083229.md](../pdf-text-md/20260424083229.md) | [pdf-text-md-ocr/20260424083229.md](../pdf-text-md-ocr/20260424083229.md) |
| 20260424084144.pdf | 42 | [pdf-text-md/20260424084144.md](../pdf-text-md/20260424084144.md) | [pdf-text-md-ocr/20260424084144.md](../pdf-text-md-ocr/20260424084144.md) |
| 20260424084257.pdf | 37 | [pdf-text-md/20260424084257.md](../pdf-text-md/20260424084257.md) | [pdf-text-md-ocr/20260424084257.md](../pdf-text-md-ocr/20260424084257.md) |

## 注意
- OCR版 (`pdf-text-md-ocr/`) は非同期で生成中のため、完了していないファイルがある場合があります。
- スキャンPDFは Canon iPR C165 スキャナ出力（PDF v1.4）で、埋め込みテキストレイヤーを持っています。
- 文字化けが多い部分は OCR 版と照合してください。
