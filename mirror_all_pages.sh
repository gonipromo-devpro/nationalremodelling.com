#!/usr/bin/env bash
# Mirror "all pages" of a site using sitemap.xml when available, fallback to full recursive wget.
# Usage: ./mirror_all_pages.sh https://example.com output_dir
# Example: ./mirror_all_pages.sh https://nationalremodelling.ca nr_mirror
set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <site_url> [output_dir]"
  exit 1
fi

SITE="$1"
OUTDIR="${2:-site_mirror}"
USER_AGENT="site-copy-bot/1.0 (+https://$({
  echo "$SITE" | sed -E 's#https?://##; s#/.*##'
}))"

# normalize
SITE=
${SITE%/}
DOMAIN=$(echo "$SITE" | sed -E 's#https?://(www\\.)?##' | sed 's#/.*##')
TMPDIR="$(mktemp -d)"
URLS_FILE="$TMPDIR/urls.txt"

cleanup() {
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

mkdir -p "$OUTDIR"

echo "Site: $SITE"
echo "Domain: $DOMAIN"
echo "Output directory: $OUTDIR"
echo

# Try to fetch sitemap.xml and extract <loc> entries
SITEMAP_URL="$SITE/sitemap.xml"
echo "Attempting to fetch sitemap: $SITEMAP_URL ..."
if curl -fsSL --max-time 20 "$SITEMAP_URL" -o "$TMPDIR/sitemap.xml"; then
  echo "sitemap.xml downloaded. Extracting URLs ..."
  python3 - <<PY > "$URLS_FILE"
import sys, xml.etree.ElementTree as ET
try:
    tree = ET.parse("$TMPDIR/sitemap.xml")
    root = tree.getroot()
    # find all namespace-aware <loc> or fallback to plain <loc>
    urls = [e.text for e in root.findall('.//{http://www.sitemaps.org/schemas/sitemap/0.9}loc')]
    if not urls:
        urls = [e.text for e in root.findall('.//loc')]
    for u in urls:
        if u and u.strip().startswith("http"):
            print(u.strip())
except Exception as e:
    # on parse error, write nothing
    pass
PY

  if [ -s "$URLS_FILE" ]; then
    echo "Found $(wc -l < "$URLS_FILE") URLs in sitemap.xml"
  else
    echo "No URLs extracted from sitemap.xml (maybe non-standard sitemap). Will fall back to wget mirror."
    rm -f "$URLS_FILE"
  fi
else
  echo "No sitemap.xml reachable (continuing with fallback wget mirror)."
fi

# If URLs file exists and non-empty, use wget with the list; otherwise use --mirror
if [ -s "$URLS_FILE" ]; then
  echo
  echo "Running wget for URL list (will fetch page requisites and convert links)..."
  # Download the pages listed and all requisites (css/js/img). Respect same-domain for files.
wget \
    --input-file="$URLS_FILE" \
    --convert-links \
    --adjust-extension \
    --page-requisites \
    --no-parent \
    --span-hosts \
    --restrict-file-names=windows \
    --domains="$DOMAIN" \
    --directory-prefix="$OUTDIR" \
    --user-agent="$USER_AGENT" \
    --wait=1 \
    --random-wait \
    --retry-connrefused \
    --tries=3 \
    --timeout=30
else
  echo
  echo "Running full recursive wget mirror (may take time)..."
  wget \
    --mirror \
    --convert-links \
    --adjust-extension \
    --page-requisites \
    --no-parent \
    --span-hosts \
    --restrict-file-names=windows \
    --domains="$DOMAIN" \
    --directory-prefix="$OUTDIR" \
    --user-agent="$USER_AGENT" \
    --wait=1 \
    --random-wait \
    --retry-connrefused \
    --tries=3 \
    --timeout=30 \
    "$SITE"
fi

echo
echo "Mirror complete. Files stored under: $OUTDIR/$DOMAIN"
echo "To serve locally: python3 -m http.server --directory \"$OUTDIR/$DOMAIN\" 8080"
echo "TIP: If you need a ZIP for transfer, run the packaging script package_mirror_zip.sh"