#!/usr/bin/env bash
# =============================================================================
# pptx_to_markdown.sh
# PPTX / PPT → Markdown 変換スクリプト
#
# 処理フロー:
#   .pptx → python-pptx で shape.text 抽出 → .md
#   .ppt  → libreoffice --headless で .pptx へ変換 → python-pptx 抽出 → .md
#
# 前提コマンド:
#   sudo apt-get install -y libreoffice-impress python3
#   python3 -m pip install python-pptx
#
# 使い方:
#   ./pptx_to_markdown.sh [PPT_DIR] [OUTPUT_DIR]
#
#   PPT_DIR    : 対象ディレクトリ (デフォルト: カレント)
#   OUTPUT_DIR : 出力先          (デフォルト: ./pptx-markdown)
# =============================================================================
set -euo pipefail

PPT_DIR="${1:-.}"
OUT_DIR="${2:-./pptx-markdown}"
CONVERT_DATE="$(date +%Y-%m-%d)"

mkdir -p "$OUT_DIR"

check_deps() {
  local missing=()
  for cmd in python3 libreoffice; do
    command -v "$cmd" &>/dev/null || missing+=("$cmd")
  done
  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "[ERROR] 以下のコマンドが見つかりません: ${missing[*]}" >&2
    echo "        sudo apt-get install -y libreoffice-impress python3" >&2
    exit 1
  fi

  python3 - <<'PY' >/dev/null 2>&1 || {
import importlib.util
import sys
sys.exit(0 if importlib.util.find_spec("pptx") else 1)
PY
    echo "[ERROR] python-pptx が見つかりません" >&2
    echo "        python3 -m pip install python-pptx" >&2
    exit 1
  }
}

convert_file() {
  local src="$1"
  local ext="${src##*.}"
  local title
  title="$(basename "$src" ".${ext}")"
  local pptx_src="$src"
  local tmpdir=""

  # .ppt は libreoffice で pptx に変換してから処理
  if [[ "${ext,,}" == "ppt" ]]; then
    echo "[INFO] .ppt → .pptx 変換中: $(basename "$src")"
    tmpdir="$(mktemp -d)"
    libreoffice --headless --convert-to pptx "$src" --outdir "$tmpdir" >/dev/null 2>&1
    pptx_src="${tmpdir}/${title}.pptx"
  fi

  local out_md="${OUT_DIR}/${title}.md"

  if [[ ! -f "$pptx_src" ]]; then
    echo "[WARN] 変換後ファイルが見つかりません: $(basename "$src")" >&2
    [[ -n "$tmpdir" ]] && rm -rf "$tmpdir"
    return
  fi

  python3 - "$pptx_src" "$out_md" "$title" "$(basename "$src")" "$CONVERT_DATE" <<'PY'
import sys
from pathlib import Path
from pptx import Presentation

pptx_src = Path(sys.argv[1])
out_md = Path(sys.argv[2])
title = sys.argv[3]
source_name = sys.argv[4]
convert_date = sys.argv[5]

method = "python-pptx (shape text extraction)"
if source_name.lower().endswith(".ppt"):
    method = "libreoffice (.ppt -> .pptx) + python-pptx (shape text extraction)"

prs = Presentation(pptx_src)
lines = [
    f"# {title}",
    "",
    f"- Source: {source_name}",
    f"- Converted: {convert_date}",
    f"- Method: {method}",
    "",
]

for idx, slide in enumerate(prs.slides, start=1):
    lines.append(f"## Slide {idx}")
    lines.append("")
    collected = []
    for shape in slide.shapes:
        text = getattr(shape, "text", "") or ""
        text = text.strip()
        if text:
            collected.append(text)
    if collected:
        for block in collected:
            for paragraph in [p.strip() for p in block.replace("\r", "\n").split("\n") if p.strip()]:
                lines.append(f"- {paragraph}")
    else:
        lines.append("- (No extractable text; likely image-based content)")
    lines.append("")

out_md.write_text("\n".join(lines), encoding="utf-8")
PY

  [[ -n "$tmpdir" ]] && rm -rf "$tmpdir"

  echo "[INFO] 完了: $(basename "$src") → $(basename "$out_md")"
}

check_deps

mapfile -t files < <(find "$PPT_DIR" -maxdepth 1 \( -iname '*.pptx' -o -iname '*.ppt' \) | sort)

if [[ ${#files[@]} -eq 0 ]]; then
  echo "[WARN] PPTX/PPT ファイルが見つかりません: ${PPT_DIR}" >&2
  exit 0
fi

echo "[INFO] ${#files[@]} 件を処理します"
for f in "${files[@]}"; do
  convert_file "$f"
done

echo "[INFO] 全処理完了。出力先: ${OUT_DIR}"
ls -1 "$OUT_DIR"
