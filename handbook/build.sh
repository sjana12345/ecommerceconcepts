#!/usr/bin/env bash
# Build script for "The Complete E-Commerce Architecture, Business, Product,
# Technology & Operations Handbook"
#
# Concatenates all chapter files (in order) into a single handbook.md, then
# (optionally) converts it to a professionally formatted PDF using pandoc.
#
# Usage:
#   ./build.sh            # builds handbook.md only
#   ./build.sh --pdf      # builds handbook.md AND handbook.pdf (requires pandoc + a LaTeX engine)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHAPTERS_DIR="$SCRIPT_DIR/chapters"
OUTPUT_MD="$SCRIPT_DIR/handbook.md"
OUTPUT_PDF="$SCRIPT_DIR/handbook.pdf"
TOC_FILE="$SCRIPT_DIR/00-MASTER-TOC.md"

echo "==> Building handbook.md from $(ls "$CHAPTERS_DIR" | wc -l | tr -d ' ') chapter files..."

# Title page + generated timestamp
{
  echo "% The Complete E-Commerce Architecture, Business, Product, Technology & Operations Handbook"
  echo "% A Shopify-First Guide to Modern Digital Commerce"
  echo "% Generated: $(date '+%Y-%m-%d')"
  echo ""
  echo '\newpage'
  echo ""
} > "$OUTPUT_MD"

# Insert the master table of contents (business/build TOC doubles as reader TOC)
cat "$TOC_FILE" >> "$OUTPUT_MD"
echo "" >> "$OUTPUT_MD"
echo '\newpage' >> "$OUTPUT_MD"
echo "" >> "$OUTPUT_MD"

# Concatenate all chapters in filename (numeric) order, each starting on a new page
shopt -s nullglob
chapter_files=("$CHAPTERS_DIR"/*.md)
IFS=$'\n' chapter_files=($(sort <<<"${chapter_files[*]}")); unset IFS
for f in "${chapter_files[@]}"; do
  cat "$f" >> "$OUTPUT_MD"
  echo "" >> "$OUTPUT_MD"
  echo '\newpage' >> "$OUTPUT_MD"
  echo "" >> "$OUTPUT_MD"
done

WORD_COUNT=$(wc -w < "$OUTPUT_MD" | tr -d ' ')
echo "==> handbook.md built successfully ($WORD_COUNT words)."

if [[ "${1:-}" == "--pdf" ]]; then
  if ! command -v pandoc &> /dev/null; then
    echo "ERROR: pandoc is not installed. Install it (e.g., 'brew install pandoc') and a PDF engine (e.g., 'brew install --cask mactex-no-gui' or 'brew install librsvg') to build the PDF." >&2
    exit 1
  fi

  echo "==> Converting handbook.md to PDF via pandoc..."
  pandoc "$OUTPUT_MD" \
    -o "$OUTPUT_PDF" \
    --from markdown \
    --pdf-engine=xelatex \
    --toc \
    --toc-depth=3 \
    --number-sections \
    -V geometry:margin=1in \
    -V mainfont="Georgia" \
    -V monofont="Menlo" \
    -V fontsize=11pt \
    -V colorlinks=true \
    --no-highlight \
    --resource-path="$SCRIPT_DIR"

  echo "==> handbook.pdf built successfully."
  echo ""
  echo "NOTE: Mermaid diagrams are rendered as fenced \`\`\`mermaid code blocks in the"
  echo "markdown source. Standard pandoc + LaTeX does NOT render Mermaid diagrams as"
  echo "images. To render them graphically in the PDF, pre-process handbook.md with"
  echo "a Mermaid-aware filter first, e.g.:"
  echo "    npx @mermaid-js/mermaid-cli -i handbook.md -o handbook-with-diagrams.md"
  echo "  or use a pandoc filter such as pandoc-mermaid-filter / mermaid-filter,"
  echo "  then run this script's pandoc step against the filtered file instead."
fi

echo "==> Done."
