#!/bin/sh
# So .env với file mẫu mà không in ra giá trị nào. Chỉ in tên biến có trong file mẫu;
# biến ngoài file mẫu chỉ được đếm, vì một dòng secret viết lỗi có thể bị hiểu nhầm là tên biến.
# Usage: check-env.sh <.env.example> <.env>
# Exit: 0 đủ, 1 còn thiếu/chưa an toàn, 2 sai tham số
set -eu
[ $# -eq 2 ] || { echo "Usage: check-env.sh <.env.example> <.env>" >&2; exit 2; }
ex=$1; env=$2
[ -f "$ex" ] || { echo "ERROR: khong tim thay file mau: $ex" >&2; exit 2; }
[ -f "$env" ] || { echo "ERROR: chua co file env: $env" >&2; exit 2; }

# awk hiểu đối số dạng a=b là phép gán, nên đường dẫn tương đối cần tiền tố ./
case "$ex" in /*|[A-Za-z]:*) ;; *) ex=./$ex ;; esac
case "$env" in /*|[A-Za-z]:*) ;; *) env=./$env ;; esac

rc=0
dir=$(dirname "$env"); base=$(basename "$env")
if git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if git -C "$dir" ls-files --error-unmatch -- "$base" >/dev/null 2>&1; then
    echo "GIT=TRACKED (nguy hiem: file dang duoc git track)"; rc=1
  elif git -C "$dir" check-ignore -q -- "$base"; then
    echo "GIT=IGNORED"
  else
    echo "GIT=NOT_IGNORED (can them vao .git/info/exclude truoc khi dien secret)"; rc=1
  fi
else
  echo "GIT=NOT_A_REPO"
fi

LC_ALL=C awk -v sq="'" '
  function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
  FNR == 1 { open = ""; sub(/^\357\273\277/, "") }
  {
    sub(/\r$/, "")
    # Đang ở trong giá trị nhiều dòng có nháy: bỏ qua đến khi gặp nháy đóng.
    if (open != "") { if (index($0, open)) open = ""; next }
    line = trim($0)
    if (line == "" || line ~ /^#/) next
    sub(/^export[ \t]+/, "", line)
    if (line !~ /^[A-Za-z_][A-Za-z0-9_.]*[ \t]*=/) { if (file == 2) odd++; next }
    p = index(line, "="); k = trim(substr(line, 1, p - 1)); v = trim(substr(line, p + 1))
    q = substr(v, 1, 1)
    if (q == "\"" || q == sq || q == "`") {
      rest = substr(v, 2); e = index(rest, q)
      if (e) v = substr(rest, 1, e - 1); else { v = rest "x"; open = q }
    } else {
      if (v ~ /^#/) v = ""
      sub(/[ \t]+#.*$/, "", v); v = trim(v)
    }
    if (file == 1) { if (!(k in want)) order[++n] = k; want[k] = v }
    else { if (k in want) { got[k] = 1; val[k] = v } else extra++ }
  }
  END {
    for (i = 1; i <= n; i++) {
      k = order[i]
      if (!(k in got)) { s = "MISSING"; bad++ }
      else if (val[k] == "") { s = (want[k] == "") ? "EMPTY" : "EMPTY_BUT_EXAMPLE_HAS_VALUE"; bad++ }
      else if (tolower(val[k]) ~ /^<.*>$|change.?me|your[_-]|replace.?me|^todo$|^x+$/) { s = "PLACEHOLDER"; bad++ }
      else if (val[k] == want[k]) s = "SAME_AS_EXAMPLE"
      else s = "SET"
      printf "%-28s %s\n", s, k
    }
    printf "total=%d need_attention=%d extra_keys=%d unparsed_lines=%d\n", n, bad, extra, odd
    exit (bad > 0)
  }
' file=1 "$ex" file=2 "$env" || rc=1
exit $rc
