#!/usr/bin/env bash
# =============================================================================
# xlsx_to_markdown.sh
# XLSX / XLS → Markdown 変換スクリプト
#
# 処理フロー:
#   .xlsx/.xlsm → openpyxl でシート内容を抽出 → .md
#   .xls        → libreoffice --headless で .xlsx へ変換後に抽出 → .md
#
# 前提コマンド:
#   sudo apt-get install -y libreoffice-calc python3
#   python3 -m pip install openpyxl
#
# 使い方:
#   ./xlsx_to_markdown.sh [SRC_DIR] [OUT_DIR]
#
#   SRC_DIR : 対象ディレクトリ (デフォルト: カレント)
#   OUT_DIR : 出力先           (デフォルト: ./xlsx-markdown)
# =============================================================================
set -euo pipefail

SRC_DIR="${1:-.}"
OUT_DIR="${2:-./xlsx-markdown}"
CONVERT_DATE="$(date +%Y-%m-%d)"

mkdir -p "$OUT_DIR"

check_deps() {
  local missing=()
  for cmd in python3 libreoffice; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
  done

  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "[ERROR] 以下のコマンドが見つかりません: ${missing[*]}" >&2
    echo "        sudo apt-get install -y libreoffice-calc python3" >&2
    exit 1
  fi

  python3 - <<'PY' >/dev/null 2>&1 || {
import importlib.util
import sys
sys.exit(0 if importlib.util.find_spec("openpyxl") else 1)
PY
    echo "[ERROR] openpyxl が見つかりません" >&2
    echo "        python3 -m pip install openpyxl" >&2
    exit 1
  }
}

convert_one() {
  local src="$1"
  local filename
  filename="$(basename "$src")"
  local stem
  stem="${filename%.*}"
  local ext="${filename##*.}"
  local lower_ext
  lower_ext="$(echo "$ext" | tr '[:upper:]' '[:lower:]')"
  local xlsx_path="$src"
  local tmpdir=""

  if [[ "$lower_ext" == "xls" ]]; then
    tmpdir="$(mktemp -d)"
    echo "[INFO] .xls → .xlsx 変換中: $filename"
    libreoffice --headless --convert-to xlsx "$src" --outdir "$tmpdir" >/dev/null 2>&1
    xlsx_path="$tmpdir/${stem}.xlsx"
    if [[ ! -f "$xlsx_path" ]]; then
      echo "[WARN] .xls の変換に失敗: $filename" >&2
      rm -rf "$tmpdir"
      return
    fi
  fi

  local out_md="$OUT_DIR/${stem}.md"

  python3 - "$xlsx_path" "$out_md" "$filename" "$CONVERT_DATE" <<'PY'
import sys
from pathlib import Path
from openpyxl import load_workbook

src = Path(sys.argv[1])
out_md = Path(sys.argv[2])
source_name = sys.argv[3]
convert_date = sys.argv[4]

wb = load_workbook(filename=src, data_only=True)

def esc(val):
    text = "" if val is None else str(val)
    text = text.replace("\r\n", " ").replace("\n", " ").replace("\r", " ")
    text = text.replace("|", "\\|")
    return text.strip()

def trim_row(row):
    data = [esc(c) for c in row]
    while data and data[-1] == "":
        data.pop()
    return data

lines = []
lines.append(f"# {Path(source_name).stem}")
lines.append("")
lines.append(f"- Source: {source_name}")
lines.append(f"- Converted: {convert_date}")
lines.append("- Method: openpyxl (sheet value extraction)")
lines.append("")

for ws in wb.worksheets:
    lines.append(f"## Sheet: {ws.title}")
    lines.append("")

    rows = []
    max_cols = 0
    for row in ws.iter_rows(values_only=True):
      trimmed = trim_row(row)
      if any(cell != "" for cell in trimmed):
          rows.append(trimmed)
          max_cols = max(max_cols, len(trimmed))

    if not rows:
      lines.append("- (No non-empty rows)")
      lines.append("")
      continue

    header = [f"Col{i}" for i in range(1, max_cols + 1)]
    lines.append("| " + " | ".join(header) + " |")
    lines.append("| " + " | ".join(["---"] * max_cols) + " |")
    for row in rows:
      padded = row + [""] * (max_cols - len(row))
      lines.append("| " + " | ".join(padded) + " |")
    lines.append("")

out_md.write_text("\n".join(lines), encoding="utf-8")
PY

  echo "[INFO] 完了: $filename → $(basename "$out_md")"

  if [[ -n "$tmpdir" ]]; then
    rm -rf "$tmpdir"
  fi
}

check_deps

mapfile -t files < <(find "$SRC_DIR" -maxdepth 1 -type f \( -iname '*.xlsx' -o -iname '*.xls' -o -iname '*.xlsm' \) | sort)

if [[ ${#files[@]} -eq 0 ]]; then
  echo "[WARN] XLSX/XLS/XLSM ファイルが見つかりません: $SRC_DIR" >&2
  exit 0
fi

echo "[INFO] ${#files[@]} 件を処理します"
for f in "${files[@]}"; do
  convert_one "$f"
done

echo "[INFO] 全処理完了。出力先: $OUT_DIR"
ls -1 "$OUT_DIR"
