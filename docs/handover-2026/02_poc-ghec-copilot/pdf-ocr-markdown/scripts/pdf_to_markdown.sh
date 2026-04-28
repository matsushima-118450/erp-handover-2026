#!/usr/bin/env bash
# =============================================================================
# pdf_to_markdown.sh
# PDF → Markdown 変換スクリプト（埋め込みテキスト抽出 + OCR 両対応）
#
# 概要:
#   指定ディレクトリ内の PDF を全件処理し、
#   (1) pdftotext による埋め込みテキスト抽出版
#   (2) pdftoppm + Tesseract による OCR 版
#   をそれぞれ別フォルダへ Markdown として出力する。
#
# 前提コマンド:
#   - poppler-utils (pdftotext, pdftoppm)
#   - tesseract-ocr, tesseract-ocr-jpn
#   インストール: sudo apt-get install -y poppler-utils tesseract-ocr tesseract-ocr-jpn
#
# 使い方:
#   ./pdf_to_markdown.sh [PDF_DIR] [OUTPUT_DIR]
#
#   PDF_DIR    : PDF が置かれたディレクトリ (デフォルト: カレントディレクトリ)
#   OUTPUT_DIR : 出力先ルート           (デフォルト: ./pdf-output)
#
# 出力構造:
#   OUTPUT_DIR/
#   ├── standard/          # pdftotext 版 (.txt / .md)
#   ├── ocr/               # Tesseract OCR 版 (.txt / .md)
#   └── comparison/        # 比較サマリー (comparison.md)
#
# 例:
#   ./pdf_to_markdown.sh /path/to/pdfs /path/to/output
# =============================================================================
set -euo pipefail

# ---- 引数処理 ---------------------------------------------------------------
PDF_DIR="${1:-.}"
OUT_DIR="${2:-./pdf-output}"
OCR_DPI="${OCR_DPI:-200}"
OCR_LANG="${OCR_LANG:-jpn+eng}"
OCR_PSM="${OCR_PSM:-6}"
CONVERT_DATE="$(date +%Y-%m-%d)"

mkdir -p "${OUT_DIR}/standard" "${OUT_DIR}/ocr" "${OUT_DIR}/comparison"

# ---- ユーティリティ ----------------------------------------------------------
check_deps() {
  local missing=()
  for cmd in pdftotext pdftoppm tesseract; do
    command -v "$cmd" &>/dev/null || missing+=("$cmd")
  done
  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "[ERROR] 以下のコマンドが見つかりません: ${missing[*]}" >&2
    echo "        sudo apt-get install -y poppler-utils tesseract-ocr tesseract-ocr-jpn" >&2
    exit 1
  fi
}

# ---- 埋め込みテキスト抽出 (標準版) ------------------------------------------
extract_standard() {
  local pdf="$1" base="$2"
  local out_txt="${OUT_DIR}/standard/${base}.txt"
  local out_md="${OUT_DIR}/standard/${base}.md"

  pdftotext -layout "$pdf" "$out_txt" 2>/dev/null || pdftotext "$pdf" "$out_txt"

  {
    echo "# ${base}"
    echo
    echo "- Source: ${pdf}"
    echo "- Converted: ${CONVERT_DATE}"
    echo "- Method: pdftotext (Poppler) — 埋め込みテキスト直接抽出"
    echo
    echo "## Extracted Text"
    echo
    cat "$out_txt"
  } > "$out_md"
}

# ---- OCR 抽出版 -------------------------------------------------------------
extract_ocr() {
  local pdf="$1" base="$2"
  local out_txt="${OUT_DIR}/ocr/${base}.txt"
  local out_md="${OUT_DIR}/ocr/${base}.md"

  local tmpdir
  tmpdir="$(mktemp -d)"

  pdftoppm -r "${OCR_DPI}" -png "$pdf" "${tmpdir}/page" >/dev/null 2>&1

  : > "$out_txt"
  while IFS= read -r img; do
    tesseract "$img" stdout -l "${OCR_LANG}" --psm "${OCR_PSM}" 2>/dev/null >> "$out_txt" || true
    printf "\n\n" >> "$out_txt"
  done < <(find "$tmpdir" -type f -name 'page-*.png' | sort)

  {
    echo "# ${base} (OCR)"
    echo
    echo "- Source: ${pdf}"
    echo "- Converted: ${CONVERT_DATE}"
    echo "- Method: pdftoppm (${OCR_DPI}dpi) + tesseract (${OCR_LANG}, psm${OCR_PSM})"
    echo
    echo "## OCR Text"
    echo
    cat "$out_txt"
  } > "$out_md"

  rm -rf "$tmpdir"
}

# ---- 比較サマリー生成 --------------------------------------------------------
build_comparison() {
  local cmp_file="${OUT_DIR}/comparison/comparison.md"
  {
    echo "# PDF Extraction Comparison"
    echo
    echo "比較日: ${CONVERT_DATE}"
    echo "PDF ディレクトリ: ${PDF_DIR}"
    echo
    echo "| PDF | Standard Bytes | OCR Bytes | Standard Lines | OCR Lines | Standard MD | OCR MD |"
    echo "|---|---:|---:|---:|---:|---|---|"

    while IFS= read -r pdfpath; do
      local pdf="${pdfpath#./}"
      local base="${pdf%.pdf}"
      local std_txt="${OUT_DIR}/standard/${base}.txt"
      local ocr_txt="${OUT_DIR}/ocr/${base}.txt"

      local std_bytes=0 ocr_bytes=0 std_lines=0 ocr_lines=0
      [[ -f "$std_txt" ]] && std_bytes=$(wc -c < "$std_txt") && std_lines=$(awk 'NF{c++} END{print c+0}' "$std_txt")
      [[ -f "$ocr_txt" ]] && ocr_bytes=$(wc -c < "$ocr_txt") && ocr_lines=$(awk 'NF{c++} END{print c+0}' "$ocr_txt")

      echo "| ${pdf} | ${std_bytes} | ${ocr_bytes} | ${std_lines} | ${ocr_lines} | standard/${base}.md | ocr/${base}.md |"
    done < <(find "${PDF_DIR}" -maxdepth 1 -type f -name '*.pdf' | sort)
  } > "$cmp_file"
  echo "[INFO] 比較サマリー: ${cmp_file}"
}

# ---- メイン -----------------------------------------------------------------
main() {
  check_deps

  local pdf_list
  mapfile -t pdf_list < <(find "${PDF_DIR}" -maxdepth 1 -type f -name '*.pdf' | sort)

  if [[ ${#pdf_list[@]} -eq 0 ]]; then
    echo "[WARN] PDF が見つかりません: ${PDF_DIR}" >&2
    exit 0
  fi

  echo "[INFO] PDF ${#pdf_list[@]} 件を処理します (DPI=${OCR_DPI}, LANG=${OCR_LANG})"

  for pdfpath in "${pdf_list[@]}"; do
    local pdf="${pdfpath#./}"
    local base="${pdf%.pdf}"
    echo "[INFO] 処理中: ${pdf}"
    extract_standard "$pdf" "$base"
    extract_ocr      "$pdf" "$base"
    echo "[INFO] 完了: ${pdf}"
  done

  build_comparison
  echo "[INFO] 全処理完了。出力先: ${OUT_DIR}"
}

main "$@"
