# Cài dependency theo lock file

Ưu tiên lệnh trong hướng dẫn của owner và CI. Bảng này chỉ dùng khi dự án không nói rõ.

| Dấu hiệu | Lệnh cài giữ nguyên lock | Đọc trước khi chạy |
|---|---|---|
| `package-lock.json` | `npm ci` | `scripts` trong package.json: preinstall, install, postinstall, prepare |
| `pnpm-lock.yaml` | `pnpm install --frozen-lockfile` | như trên; trường `packageManager` cho biết version |
| `yarn.lock` (v1) | `yarn install --frozen-lockfile` | như trên |
| `yarn.lock` (Berry, có `.yarnrc.yml`) | `yarn install --immutable` | như trên; `.yarn/plugins` |
| `bun.lock`, `bun.lockb` | `bun install --frozen-lockfile` | như trên |
| `uv.lock` | `uv sync --frozen` | `pyproject.toml` build backend |
| `poetry.lock` | `poetry install` | như trên |
| `requirements.txt` | tạo venv, `pip install -r requirements.txt` | dòng trỏ tới URL hoặc git |
| `Pipfile.lock` | `pipenv sync` | |
| `go.sum` | `go mod download` | `replace` trong go.mod, `go generate` |
| `Cargo.lock` | `cargo build --locked` | `build.rs` |
| `pom.xml` | `./mvnw` nếu có, không thì `mvn` | plugin exec; `.mvn/` |
| `build.gradle(.kts)` | `./gradlew build` | `settings.gradle`, init script |
| `*.csproj`, `*.sln` | `dotnet restore` (có `packages.lock.json`: thêm `--locked-mode`) | `nuget.config`, target tùy biến |
| `composer.lock` | `composer install` | `scripts` trong composer.json |
| `Gemfile.lock` | `bundle config set --local frozen true`, `bundle install` | `.ruby-version`; lệnh config ghi `.bundle/config` trong repo |

Nhiều lock file cùng lúc: xem CI và trường `packageManager` dùng cái nào, còn mơ hồ thì hỏi.

## Runtime
`.nvmrc`, `.python-version`, `.tool-versions`, `engines`, `global.json`, image trong Dockerfile và CI.
Ưu tiên version manager có sẵn trên máy (nvm, fnm, pyenv, sdkman, mise) để không đổi version toàn hệ thống.

## Kiểm tra nhanh

| Việc | Windows (PowerShell) | macOS / Linux |
|---|---|---|
| Ai giữ port | `Get-NetTCPConnection -LocalPort 5432 -State Listen` rồi `Get-Process -Id <OwningProcess>` | `lsof -nP -iTCP:5432 -sTCP:LISTEN` |
| Disk | `Get-PSDrive -PSProvider FileSystem` | `df -h .` |
| Docker daemon | `docker info` | `docker info` |
| Container, port | `docker ps --format "table {{.Names}}\t{{.Ports}}"` | như bên |
| Volume | `docker volume ls` | như bên |

## Lỗi hay gặp trên Windows
- Script `sh` lỗi `\r: command not found`: file bị checkout CRLF. Dùng WSL hoặc Git Bash; không đổi line ending hàng loạt trong repo.
- Đường dẫn quá dài, native module thiếu build tools: cần cài mức hệ thống nên phải hỏi.
- Bind mount chậm hoặc không hot reload: đặt repo trong filesystem của WSL.
