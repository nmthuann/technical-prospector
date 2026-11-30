#!/bin/sh
# Thống kê churn, bug-fix commit và bus factor từ git log. Chỉ đọc.
# Usage: hotspots.sh [repo-dir] [since] [path]
set -eu
repo=${1:-.}; since=${2:-12 months ago}; scope=${3:-.}
cd -- "$repo" || exit 1
cd -- "$(git rev-parse --show-toplevel 2>/dev/null || { echo "ERROR: khong phai git repo" >&2; exit 1; })"
g() { git --no-pager -c core.quotepath=off -c log.showSignature=false "$@"; }
g rev-parse -q --verify HEAD >/dev/null || { echo "ERROR: repo chua co commit" >&2; exit 1; }

total=$(g rev-list --count --no-merges --since="$since" HEAD -- "$scope")
echo "## Pham vi"
echo "since: $since"
echo "path: $scope"
echo "commits (khong tinh merge): $total"
if [ "$(g rev-parse --is-shallow-repository)" = true ]; then
  echo "CANH BAO: shallow clone, so lieu khong day du"
fi
[ "$total" -gt 0 ] || { echo "Khong co commit trong khoang nay, hay noi rong 'since'."; exit 0; }

noise='(^|/)(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|poetry\.lock|uv\.lock|go\.sum|Cargo\.lock|composer\.lock|Gemfile\.lock|CHANGELOG\.md)$|(^|/)generated/|\.(md|mdx|mdc)$|(^|/)(node_modules|dist|vendor|\.next)/|\.(min\.(js|css)|map|snap)$'
fix='(^|[^[:alpha:]])(fix(e[sd])?|bug(fix)?|hotfix|revert|regression|sửa lỗi|vá lỗi)([^[:alpha:]]|$)'
rank() { grep -v '^$' | grep -Ev -- "$noise" | sort | uniq -c | sort -rn || true; }

echo; echo "## Churn: so commit cham vao file (top 20)"
hot=$(g log --no-merges --since="$since" --format= --name-only HEAD -- "$scope" | rank | head -n 20)
printf '%s\n' "$hot"

echo; echo "## Bug-fix: file xuat hien trong commit sua loi (top 15)"
echo "bugfix_commits: $(g rev-list --count --no-merges --since="$since" -i -E --grep="$fix" HEAD -- "$scope")"
g log --no-merges --since="$since" -i -E --grep="$fix" --format= --name-only HEAD -- "$scope" | rank | head -n 15

echo; echo "## Bus factor cua cac file churn cao (top 10, toan bo lich su)"
echo "so_tac_gia | ty_trong_tac_gia_chinh | file"
printf '%s\n' "$hot" | head -n 10 | sed 's/^ *[0-9][0-9]* //' | while IFS= read -r f; do
  [ -n "$f" ] || continue
  g log --no-merges --format=%aN HEAD -- ":(literal)$f" | sort | uniq -c | sort -rn |
    awk -v f="$f" '{n=$1; s+=n; if(NR==1) m=n} END{ if(s) printf "%d | %d%% | %s\n", NR, m*100/s, f }'
done

echo; echo "## Commit revert/hotfix gan nhat (toi da 10)"
g log --no-merges --since="$since" -i -E --grep='revert|hotfix' --format='%h %cs %s' -n 10 HEAD -- "$scope"
