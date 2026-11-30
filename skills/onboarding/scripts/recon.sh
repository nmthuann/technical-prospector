#!/bin/sh
# Quét nhanh repo: chỉ liệt kê tên file theo nhóm, không đọc nội dung, không sửa gì.
# Usage: recon.sh [repo-dir]
set -eu
target=${1:-.}
cd -- "$target" || exit 1
LC_ALL=C; export LC_ALL

list=$(mktemp); trap 'rm -f "$list"' EXIT
g() { git -c core.fsmonitor=false -c core.quotepath=off "$@"; }

if top=$(git rev-parse --show-toplevel 2>/dev/null); then
  cd -- "$top"
  echo "## Git"
  echo "root: $top"
  echo "commit: $(g rev-parse --short HEAD 2>/dev/null || echo 'chua co commit')"
  echo "branch: $(g symbolic-ref --short -q HEAD || echo detached)"
  echo "commits: $(g rev-list --count HEAD 2>/dev/null || echo 0)"
  echo "last_commit: $(g log -1 --format=%cs 2>/dev/null || true)"
  echo "shallow: $(g rev-parse --is-shallow-repository)"
  g ls-files -co --exclude-standard > "$list"
else
  echo "## Git"; echo "khong phai git repo"
  find . -type d \( -name node_modules -o -name .venv -o -name venv -o -name vendor -o -name target \
    -o -name dist -o -name build -o -name .next -o -name __pycache__ \) -prune -o -type f -print \
    | sed 's#^\./##' > "$list"
fi

echo; echo "## Quy mo"
echo "files: $(wc -l < "$list" | tr -d ' ')"
echo "top_extensions:"
sed -n 's#.*/##; s/.*[^.]\.\([A-Za-z0-9]\{1,10\}\)$/\1/p' "$list" | sort | uniq -c | sort -rn | head -n 12

echo; echo "## Thu muc chinh (so file)"
awk -F/ 'NF==1{c["."]++;next}{c[(NF>2)?$1"/"$2:$1]++} END{for(k in c) printf "%6d %s\n",c[k],k}' "$list" | sort -rn | head -n 30

group() { # $1 tiêu đề, $2 regex
  hits=$(grep -Ei -- "$2" "$list" || true)
  [ -n "$hits" ] || { printf '\n## %s\n(khong tim thay)\n' "$1"; return 0; }
  n=$(printf '%s\n' "$hits" | wc -l | tr -d ' ')
  printf '\n## %s (%s)\n' "$1" "$n"
  printf '%s\n' "$hits" | head -n 40
  if [ "$n" -gt 40 ]; then echo "... con $((n - 40)) file"; fi
}

group "Tai lieu" '(^|/)(readme|contributing|changelog|architecture|design|security|onboarding|codeowners|guide)[^/]*$|(^|/)(docs?|adrs?|decisions|rfcs?|wiki)/.*\.(md|mdx|mdc|adoc|rst|txt|puml|mmd|drawio|pdf|docx)$|(openapi|swagger|asyncapi)[^/]*\.(ya?ml|json)$'
group "ADR va quyet dinh" '(^|/)(adrs?|decisions?)(/|[^/]*\.(md|mdx|mdc|adoc)$)|(^|/)[0-9]{3,4}-[a-z][^/]*\.md$|quyet-?dinh'
group "Ke hoach va nhat ky (doc neu can ly do)" '(^|/)(plans?|journals?|specs?|proposals?|postmortems?)/.*\.(md|mdx|mdc)$'
group "Rule cho AI Agent" '(^|/)(agents?|claude|gemini)(\.local)?\.md$|(^|/)\.(cursorrules|windsurfrules|clinerules)|(^|/)\.cursor/rules/|copilot-instructions\.md$|(^|/)\.claude/'
group "Manifest" '(^|/)(package\.json|pom\.xml|build\.gradle(\.kts)?|settings\.gradle(\.kts)?|requirements[^/]*\.txt|pyproject\.toml|pipfile|go\.(mod|work)|cargo\.toml|gemfile|composer\.json|pubspec\.yaml|mix\.exs|pnpm-workspace\.yaml|turbo\.json|nx\.json|[^/]+\.(sln|slnx|csproj|fsproj))$'
group "Lock file" '(^|/)(package-lock\.json|npm-shrinkwrap\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|poetry\.lock|uv\.lock|pipfile\.lock|go\.sum|cargo\.lock|gemfile\.lock|composer\.lock|packages\.lock\.json|gradle\.lockfile|pubspec\.lock|mix\.lock)$'
group "Runtime version" '(^|/)(\.nvmrc|\.node-version|\.python-version|\.ruby-version|\.java-version|\.tool-versions|\.sdkmanrc|mise\.toml|global\.json|rust-toolchain(\.toml)?)$'
group "Entry point (goi y)" '(^|/)(main|index|app|server|program|manage|wsgi|asgi|worker|bootstrap|artisan)(\.[a-z]+)?$|(^|/)cmd/[^/]+/main\.go$|application\.(java|kt)$'
group "Env mau va config" '(^|/)\.env[^/]*(example|sample|template|dist)[^/]*$|(^|/)(appsettings[^/]*\.json|application[^/]*\.(ya?ml|properties))$|(^|/)config/[^/]+$'
group "Container va ha tang" '(^|/)(dockerfile|containerfile)[^/]*$|(^|/)(docker-)?compose[^/]*\.ya?ml$|\.(tf|tfvars\.example|bicep)$|(^|/)(chart\.yaml|kustomization\.ya?ml|serverless\.ya?ml|template\.yaml|procfile|fly\.toml|render\.yaml|vercel\.json|netlify\.toml)$|(^|/)(k8s|helm|deploy|infra|terraform|ansible)/'
group "CI/CD" '(^|/)\.github/workflows/|(^|/)\.gitlab-ci[^/]*\.ya?ml$|(^|/)jenkinsfile|(^|/)azure-pipelines|(^|/)\.circleci/|bitbucket-pipelines\.yml$|(^|/)\.drone\.yml$'
group "Quy trinh git va review" '(^|/)(codeowners|pull_request_template[^/]*|\.pre-commit-config\.yaml|lefthook\.ya?ml|commitlint[^/]*|\.releaserc[^/]*|renovate\.json5?|dependabot\.yml)$|(^|/)\.husky/|(^|/)\.changeset/'
group "Schema va migration" '(^|/)(migrations?|migrate|flyway|liquibase|alembic|changelog)/|\.prisma$|schema\.(sql|rb|graphql)$|\.proto$|(^|/)(entities|models)/'
group "Job, queue, event" '(^|/)(jobs?|workers?|queues?|consumers?|producers?|listeners?|subscribers?|schedulers?|cron|tasks|webhooks?|events?)/'
group "Test" '(^|/)(tests?|__tests__|specs?|e2e|cypress|playwright)/|[._-](test|spec)\.[a-z]+$|(^|/)test_[^/]+\.py$|tests?\.(java|kt|cs)$'
group "Script chay" '(^|/)(makefile|justfile|taskfile\.ya?ml|setup\.(sh|ps1)|install\.(sh|ps1))$|(^|/)(scripts|bin)/[^/]+$'
