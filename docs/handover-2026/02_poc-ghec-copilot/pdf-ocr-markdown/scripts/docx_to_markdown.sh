#!/usr/bin/env bash
set -euo pipefail
cd /workspaces/mizuho-pj

OUT="docs/handover-2026/04_sources/docx-markdown"
mkdir -p "$OUT"

while IFS= read -r docx; do
  base="$(basename "$docx" .docx | sed 's/ /-/g; s/[：:()]//g; s/--*/-/g; s/-$//')"
  out_md="${OUT}/${base}.md"
  pandoc "$docx" -f docx -t gfm --wrap=none -o "$out_md" 2>/dev/null
  echo "done: $(basename "$docx") → ${base}.md"
done < <(find . -maxdepth 1 -name '*.docx' | sort)

echo "--- 変換完了 ---"
ls -1 "$OUT"
