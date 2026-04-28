# OCR Text-MD フォルダ

このフォルダには、`pdftoppm (200dpi) + Tesseract (jpn+eng, psm6)` で生成した OCR 版テキストと Markdown ファイルを保管します。

## 比較方法
→ [../comparison/pdf-extraction-comparison.md](../comparison/pdf-extraction-comparison.md)

## 注意
OCR は 131 ページ分の処理があるため、生成完了まで時間がかかります。  
完了次第、各 PDF に対応する `.txt` / `.md` ファイルが以下の命名規則で追加されます。

- `YYYYMMDDHHMMSS.txt` — OCR テキスト本文
- `YYYYMMDDHHMMSS.md` — ヘッダー + OCR テキストを含む Markdown
