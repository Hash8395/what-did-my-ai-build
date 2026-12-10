#!/usr/bin/env bash
# Build the distributable packages.
#
#   dist/what-did-my-ai-build-<version>.zip       free edition (GitHub + marketplaces)
#   dist/what-did-my-ai-build-pro-<version>.zip   paid edition, only if a Pro source exists
#
# The Pro source is intentionally kept OUT of this public repository:
#   PRO_SRC=../wtfmyiabuild-pro/src bash scripts/build-package.sh
#
# Nothing here modifies the repository; zips land in dist/ (gitignored).

set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VERSION="$(grep -m1 '^  version:' SKILL.md | sed -E 's/.*version: *//; s/"//g')"
[ -n "$VERSION" ] || { echo "ERROR: cannot read version from SKILL.md" >&2; exit 1; }

DIST="$ROOT/dist"
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/wdmai-build.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT

mkdir -p "$DIST"
rm -f "$DIST/what-did-my-ai-build-$VERSION.zip"

# --- Free edition -----------------------------------------------------------
# name of the SKILL must match the parent folder name.
FREE_STAGE="$STAGE/what-did-my-ai-build"
mkdir -p "$FREE_STAGE/scripts"
cp SKILL.md LICENSE.md "$FREE_STAGE/"
cp -R references "$FREE_STAGE/"
# Only the runtime script ships; the packaging script is dev-only.
cp scripts/inventory.sh "$FREE_STAGE/scripts/"
chmod +x "$FREE_STAGE/scripts/inventory.sh"
find "$FREE_STAGE" -name '.DS_Store' -delete

( cd "$STAGE" && zip -qr "$DIST/what-did-my-ai-build-$VERSION.zip" what-did-my-ai-build )
echo "built  dist/what-did-my-ai-build-$VERSION.zip"

# --- Pro edition (optional) -------------------------------------------------
PRO_SRC="${PRO_SRC:-$ROOT/../wtfmyiabuild-pro/src}"
PRO_MAIN="$PRO_SRC/SKILL.md"

if [ -f "$PRO_MAIN" ]; then
  PRO_VERSION="$(grep -m1 '^  version:' "$PRO_MAIN" | sed -E 's/.*version: *//; s/"//g')"
  [ -n "$PRO_VERSION" ] || { echo "ERROR: cannot read version from $PRO_MAIN" >&2; exit 1; }

  rm -f "$DIST/what-did-my-ai-build-pro-$PRO_VERSION.zip"
  PRO_STAGE="$STAGE/what-did-my-ai-build-pro"
  mkdir -p "$PRO_STAGE"
  # Self-contained by design: a single SKILL.md, no scripts, no external references.
  cp "$PRO_MAIN" "$PRO_STAGE/"
  find "$PRO_STAGE" -name '.DS_Store' -delete

  ( cd "$STAGE" && zip -qr "$DIST/what-did-my-ai-build-pro-$PRO_VERSION.zip" what-did-my-ai-build-pro )
  echo "built  dist/what-did-my-ai-build-pro-$PRO_VERSION.zip"
else
  echo "skip   pro edition (no source at $PRO_MAIN)"
fi

echo
echo "Packages in $DIST:"
ls -1 "$DIST"
