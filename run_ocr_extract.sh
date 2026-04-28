#!/usr/bin/env bash
set -euo pipefail
cd /workspaces/mizuho-pj
mkdir -p docs/handover-2026/04_sources/pdf-text-md-ocr
mkdir -p docs/handover-2026/04_sources/comparison

while IFS= read -r pdfpath; do
  pdf="${pdfpath#./}"
  base="${pdf%.pdf}"
  out_txt="docs/handover-2026/04_sources/pdf-text-md-ocr/${base}.txt"
  out_md="docs/handover-2026/04_sources/pdf-text-md-ocr/${base}.md"

  tmpdir="$(mktemp -d)"
  pdftoppm -r 200 -png "$pdf" "$tmpdir/page" >/dev/null 2>&1

  : > "$out_txt"
  while IFS= read -r img; do
    tesseract "$img" stdout -l jpn+eng --psm 6 2>/dev/null >> "$out_txt" || true
    printf "\n\n" >> "$out_txt"
  done < <(find "$tmpdir" -type f -name 'page-*.png' | sort)

  {
    echo "# ${base} (OCR)"
    echo
    echo "- Source: ${pdf}"
    echo "- Converted: 2026-04-28"
    echo "- Method: pdftoppm (200dpi) + tesseract (jpn+eng, psm6)"
    echo
    echo "## OCR Text"
    echo
    cat "$out_txt"
  } > "$out_md"

  rm -rf "$tmpdir"
  echo "OCR done: ${pdf}"
done < <(find . -maxdepth 1 -type f -name '*.pdf' | sort)

cmp_file="docs/handover-2026/04_sources/comparison/pdf-extraction-comparison.md"
{
  echo "# PDF Extraction Comparison"
  echo
  echo "比較日: 2026-04-28"
  echo
  echo "| PDF | Standard TXT Bytes | OCR TXT Bytes | Standard Non-empty Lines | OCR Non-empty Lines | Standard MD | OCR MD |"
  echo "|---|---:|---:|---:|---:|---|---|"

  while IFS= read -r pdfpath; do
    pdf="${pdfpath#./}"
    base="${pdf%.pdf}"
    std_txt="docs/handover-2026/04_sources/pdf-text-md/${base}.txt"
    ocr_txt="docs/handover-2026/04_sources/pdf-text-md-ocr/${base}.txt"
    std_md="docs/handover-2026/04_sources/pdf-text-md/${base}.md"
    ocr_md="docs/handover-2026/04_sources/pdf-text-md-ocr/${base}.md"

    std_bytes=$(wc -c < "$std_txt")
    ocr_bytes=$(wc -c < "$ocr_txt")
    std_lines=$(awk 'NF{c++} END{print c+0}' "$std_txt")
    ocr_lines=$(awk 'NF{c++} END{print c+0}' "$ocr_txt")

    echo "| ${pdf} | ${std_bytes} | ${ocr_bytes} | ${std_lines} | ${ocr_lines} | ${std_md} | ${ocr_md} |"
  done < <(find . -maxdepth 1 -type f -name '*.pdf' | sort)
} > "$cmp_file"
