#!/bin/sh
# Xác định nơi lưu tài liệu cá nhân cho một repo.
# Usage: workspace.sh path|init [repo-dir] [home|repo]
# Chỉ "init" mới tạo file. Không bao giờ sửa file được git track.
set -eu

usage() { echo "Usage: workspace.sh path|init [repo-dir] [home|repo]" >&2; exit 2; }
die() { echo "ERROR: $*" >&2; exit 1; }

action=${1:-}; target=${2:-.}; mode=${3:-auto}
case "$action" in path|init) ;; *) usage ;; esac
case "$mode" in auto|home|repo) ;; *) usage ;; esac
[ -d "$target" ] || die "khong tim thay thu muc: $target"

native() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s\n' "$1"; fi; }
posix()  { if command -v cygpath >/dev/null 2>&1; then cygpath -u "$1"; else printf '%s\n' "$1"; fi; }
sanitize() { tr '[:upper:]' '[:lower:]' | sed -e 's#/#__#g' -e 's/[^a-z0-9._-]/-/g' -e 's/^[.-]*//'; }

is_git=no
if root=$(git -C "$target" rev-parse --show-toplevel 2>/dev/null); then is_git=yes; else root=$target; fi
root=$(CDPATH= cd -- "$root" && pwd -P)

# Slug lấy từ remote để mọi clone/worktree của một repo dùng chung thư mục.
# Phần user:token@ trong URL bị bỏ để credential không lọt vào tên thư mục.
slug=
if [ "$is_git" = yes ]; then
  url=$(git -C "$root" remote get-url origin 2>/dev/null || true)
  case "$url" in
    file://*|/*|.*|[A-Za-z]:[/\\]*|*\\*) url= ;;
    *://*) url=$(printf '%s' "$url" | sed -E -e 's#^[^:]+://##' -e 's#^[^/]*@##' -e 's#^([^/:]+):[0-9]+/#\1/#') ;;
    *:*)   url=$(printf '%s' "$url" | sed -E -e 's#^[^/]*@##' -e 's#:/*#/#') ;;
    *)     url= ;;
  esac
  url=$(printf '%s' "$url" | sed -E -e 's#[?\#].*$##' -e 's#/+$##' -e 's#\.git$##')
  [ -z "$url" ] || slug=$(printf '%s' "$url" | sanitize)
fi
if [ -z "$slug" ]; then
  # Không có remote: tên thư mục + checksum đường dẫn, tránh trùng giữa hai thư mục cùng tên.
  # Worktree của cùng repo phải cho cùng kết quả nên lấy theo git common dir.
  key=$root
  if [ "$is_git" = yes ]; then
    common=$(git -C "$root" rev-parse --git-common-dir)
    key=$(CDPATH= cd -- "$root" && CDPATH= cd -- "$common" && pwd -P)
  fi
  name=$root
  case "$key" in */.git) name=${key%/.git} ;; esac
  sum=$(printf '%s' "$key" | cksum | cut -d' ' -f1)
  slug="local__$(basename "$name" | sanitize)-$sum"
fi

in_repo="$root/.technical-prospector"
tracked_in_repo() { [ -n "$(git -C "$root" ls-files -- .technical-prospector 2>/dev/null | head -n 1)" ]; }
ignored_in_repo() { git -C "$root" check-ignore -q .technical-prospector/NOTES.md 2>/dev/null; }

if [ "$mode" = auto ]; then
  mode=home
  if [ "$is_git" = yes ] && [ -d "$in_repo" ] && [ ! -L "$in_repo" ] && ignored_in_repo && ! tracked_in_repo; then mode=repo; fi
fi

if [ "$mode" = repo ]; then
  [ "$is_git" = yes ] || die "mode repo can git repo; hay dung mode home"
  [ ! -L "$in_repo" ] || die ".technical-prospector la symlink; hay dung mode home"
  ! tracked_in_repo || die ".technical-prospector dang duoc git track; hay dung mode home"
  out=$in_repo
else
  base=${TECHNICAL_PROSPECTOR_HOME:-}
  if [ -z "$base" ]; then
    h=${HOME:-${USERPROFILE:-}}
    [ -n "$h" ] || die "khong xac dinh duoc HOME; hay dat TECHNICAL_PROSPECTOR_HOME"
    base="$h/technical-prospector"
  fi
  base=$(posix "$base")
  case "$base" in /*) ;; *) die "TECHNICAL_PROSPECTOR_HOME phai la duong dan tuyet doi" ;; esac
  # Chặn trường hợp đặt thư mục cá nhân vào bên trong repo đang phân tích. So theo thư mục
  # có thật gần nhất để symlink và khác biệt hoa/thường không đánh lừa được kiểm tra.
  probe=$base
  while [ ! -d "$probe" ]; do probe=$(dirname "$probe"); done
  probe=$(CDPATH= cd -- "$probe" && pwd -P)
  while :; do
    if [ "$probe" -ef "$root" ]; then die "TECHNICAL_PROSPECTOR_HOME nam trong repo dang phan tich"; fi
    parent=$(dirname "$probe"); [ "$parent" != "$probe" ] || break
    probe=$parent
  done
  out="$base/projects/$slug"
fi

if [ "$action" = init ]; then
  if [ "$mode" = repo ] && ! ignored_in_repo; then
    ex=$(git -C "$root" rev-parse --git-path info/exclude)
    case "$ex" in /*|[A-Za-z]:*) ;; *) ex="$root/$ex" ;; esac
    mkdir -p "$(dirname "$ex")"
    # File cũ có thể thiếu newline cuối, ghi nối thẳng sẽ làm hỏng rule cuối cùng.
    if [ -s "$ex" ] && [ -n "$(tail -c 1 "$ex")" ]; then echo >> "$ex"; fi
    echo '/.technical-prospector/' >> "$ex"
    ignored_in_repo || die "chua an duoc .technical-prospector khoi git; hay dung mode home"
  fi
  mkdir -p "$out"
  if [ ! -e "$out/NOTES.md" ]; then
    printf '# Ghi chú cá nhân\n\nFile này của bạn. AI chỉ đọc, không sửa.\n' > "$out/NOTES.md"
  fi
fi

echo "PROJECT=$slug"
echo "MODE=$mode"
echo "REPO=$(native "$root")"
echo "OUTPUT=$(native "$out")"
for f in NOTES.md ONBOARDING.md LOCAL_SETUP.md SETUP_LOG.md ARCHITECTURE_DISCOVERY.md; do
  if [ -f "$out/$f" ]; then echo "EXISTS=$f"; fi
done
