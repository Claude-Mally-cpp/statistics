#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "$0")/tidy-common.sh"

# Toggle to enforce (1 = block on diagnostics; 0 = just warn)
ENFORCE=${ENFORCE:-0}
PRESET=${PRESET:-$(tidy_default_preset debug)}
DEFAULT_DB="out/build/$PRESET"
FALLBACK_DB="build/$PRESET"
DB=${DB:-}
ROOT=${ROOT:-"$(pwd)"}
CLANG_TIDY_BIN=${CLANG_TIDY_BIN:-clang-tidy}
HEADER_FILTER=${HEADER_FILTER:-"^${ROOT}/(include|test)/"}
EXCLUDE_HEADER_FILTER=${EXCLUDE_HEADER_FILTER:-'(^|.*/)(out/build|build|_deps|third_party|external|vendor)/'}

DB_CANDIDATES=()
if [ -n "$DB" ]; then
  DB_CANDIDATES+=("$DB")
else
  DB_CANDIDATES+=("$DEFAULT_DB" "$FALLBACK_DB")
fi

HEADER_FILTER_ARGS=("-header-filter=$HEADER_FILTER")
if "$CLANG_TIDY_BIN" --help 2>&1 | grep -q -- '--exclude-header-filter'; then
  HEADER_FILTER_ARGS+=("-exclude-header-filter=$EXCLUDE_HEADER_FILTER")
else
  echo "$CLANG_TIDY_BIN does not support --exclude-header-filter; continuing without it"
fi

TIDY_ARGS=()
if [ "${ENFORCE}" = "1" ]; then
  TIDY_ARGS+=("--warnings-as-errors=*")
fi

if ! resolve_compile_db "PRESET=$PRESET bash ./tidy-prepare.sh" "${DB_CANDIDATES[@]}"; then
  exit 0
fi
DB="$RESOLVED_CLANG_TIDY_DB"

# Collect staged C/C++ files
FILES=()
while IFS= read -r -d '' file; do
  case "$file" in
    *.c|*.cc|*.cxx|*.cpp|*.h|*.hh|*.hpp|*.hxx) FILES+=("$file") ;;
  esac
done < <(git diff --cached --name-only -z --diff-filter=ACMR)

(( ${#FILES[@]} )) || exit 0

echo "Running clang-tidy on staged files..."
STATUS=0
for f in "${FILES[@]}"; do
  "$CLANG_TIDY_BIN" "$f" -p "$DB" -quiet ${TIDY_ARGS[@]+"${TIDY_ARGS[@]}"} "${HEADER_FILTER_ARGS[@]}" || STATUS=1
done

if [ "${ENFORCE}" = "1" ] && [ "${STATUS:-0}" -ne 0 ]; then
  echo "❌ clang-tidy found issues. Fix or set ENFORCE=0 to warn only."
  exit 1
fi

echo "✅ clang-tidy finished (ENFORCE=${ENFORCE})."
