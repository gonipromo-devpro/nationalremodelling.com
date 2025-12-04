#!/usr/bin/env bash
# Package a local project directory into a zip (or tar.gz if zip isn't installed).
# Usage: ./package_project_zip.sh <project_dir> [output_zip_name]
# Example: ./package_project_zip.sh ./my-site nationalremodelling_site.zip
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <project_dir> [output_zip_name]"
  exit 1
fi

PROJECT_DIR="$1"
OUT_NAME=""){2:-$(basename "$PROJECT_DIR")_$(date +%Y%m%d_%H%M%S).zip}"

if [ ! -d "$PROJECT_DIR" ]; then
  echo "Error: directory not found: $PROJECT_DIR"
  exit 2
fi

# Patterns to exclude from the archive
EXCLUDES=(
  ".git"
  "node_modules"
  ".cache"
  ".venv"
  "*.env"
  "*.key"
  "*.pem"
  "*.log"
  ".DS_Store"
)

# Build exclude args for zip or tar
if command -v zip >/dev/null 2>&1; then
  echo "Creating ZIP: $OUT_NAME"
  cd "$(dirname "$PROJECT_DIR")"
  ZIP_ARGS=()
  for pat in "${EXCLUDES[@]}"; do
    ZIP_ARGS+=( -x "$pat" )
  done
  zip -r "../$OUT_NAME" "$(basename "$PROJECT_DIR")" "${ZIP_ARGS[@]}"
  echo "ZIP created at: $(pwd)/../$OUT_NAME"
else
  echo "zip not found; falling back to tar.gz"
  TAR_NAME="${OUT_NAME%.zip}.tar.gz"
  cd "$(dirname "$PROJECT_DIR")"
  TAR_EXCLUDES=()
  for pat in "${EXCLUDES[@]}"; do
    TAR_EXCLUDES+=( --exclude="$pat" )
  done
  tar -czf "../$TAR_NAME" "${TAR_EXCLUDES[@]}" "$(basename "$PROJECT_DIR")"
  echo "tar.gz created at: $(pwd)/../$TAR_NAME"
fi
