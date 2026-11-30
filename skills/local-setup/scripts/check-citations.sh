#!/bin/sh
# Kiểm mọi trích dẫn `path/file.ext:line` trong tài liệu: file có tồn tại, dòng có trong phạm vi. Chỉ đọc.
# Cho phép đường dẫn rút gọn (auth/service.ts) nếu chỉ khớp đúng một file trong repo.
# Không kiểm được dòng đó có nói đúng điều tài liệu viết hay không.
# Usage: check-citations.sh <repo-dir> <file.md>...
# Exit: 0 ổn, 1 có trích dẫn sai, 2 sai tham số
set -eu
[ $# -ge 2 ] || { echo "Usage: check-citations.sh <repo-dir> <file.md>..." >&2; exit 2; }
repo=$1; shift
[ -d "$repo" ] || { echo "ERROR: khong tim thay thu muc: $repo" >&2; exit 2; }
for d in "$@"; do [ -f "$d" ] || { echo "ERROR: khong tim thay tai lieu: $d" >&2; exit 2; }; done

list=$(mktemp); cites=$(mktemp); trap 'rm -f "$list" "$cites"' EXIT
if top=$(git -C "$repo" rev-parse --show-toplevel 2>/dev/null); then
  repo=$top
  git -C "$repo" -c core.fsmonitor=false -c core.quotepath=off ls-files -co --exclude-standard > "$list"
else
  (cd -- "$repo" && find . -type d -name node_modules -prune -o -type f -print | sed 's#^\./##') > "$list"
fi

for d in "$@"; do
  grep -oE '[^][:space:]`"(|,;:]*[][A-Za-z0-9_./@()-]+\.[A-Za-z][A-Za-z0-9]*:[0-9]+([,-][0-9]+)*' "$d" |
    grep -vE '^(https?|[A-Za-z0-9.-]+\.(com|vn|io|dev|local|net|org)):' | sort -u |
    awk -v d="$d" '{ p = match($0, /:[0-9][0-9,-]*$/); print substr($0, 1, p - 1) "\t" substr($0, p + 1) "\t" d }' || true
done > "$cites"

tab=$(printf '\t')
total=0; bad=0
while IFS="$tab" read -r f lines d; do
  total=$((total + 1))
  hit=$(awk -v f="$f" '$0 == f { print; exit }' "$list")
  if [ -z "$hit" ]; then
    hit=$(awk -v f="/$f" 'length($0) >= length(f) && substr($0, length($0) - length(f) + 1) == f' "$list")
    n=$(printf '%s' "$hit" | grep -c . || true)
    if [ "$n" -eq 0 ]; then echo "MISSING       $f:$lines  ($d)"; bad=$((bad + 1)); continue; fi
    if [ "$n" -gt 1 ]; then echo "AMBIGUOUS($n) $f:$lines  ($d)"; bad=$((bad + 1)); continue; fi
  fi
  max=$(printf '%s\n' "$lines" | tr ',-' '\n\n' | sort -n | tail -n 1)
  have=$(awk 'END { print NR }' "$repo/$hit" 2>/dev/null || echo 0)
  if [ "$max" -gt "$have" ]; then echo "OUT_OF_RANGE  $f:$lines, file co $have dong  ($d)"; bad=$((bad + 1)); fi
done < "$cites"

echo "citations=$total bad=$bad"
[ "$bad" -eq 0 ]
