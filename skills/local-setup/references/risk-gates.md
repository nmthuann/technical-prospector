# Cổng rủi ro

Không chắc một lệnh thuộc nhóm nào thì xếp vào nhóm chặt hơn.

## Tự làm
- Đọc file, kiểm tra version, port, disk, trạng thái Docker
- Ghi vào `$OUT`

## Tự làm sau khi plan được duyệt
- Cài dependency theo lock file, trong phạm vi dự án
- Tạo `.env` khi chưa có và đã được git ignore
- Khởi động container, volume mới của dự án
- Build, start, chạy test không đụng dữ liệu hoặc dịch vụ thật

## Hỏi riêng từng lần
- Cài hoặc gỡ phần mềm mức hệ thống, đổi version mặc định, sửa PATH, registry, hosts, firewall
- Chạy với quyền admin/sudo
- Chạy migration, seed (theo bước 6)
- Sửa bất kỳ file nào được git track
- Đổi port, tắt tiến trình, dừng container không do phiên này tạo
- Chạy script tải từ mạng: tải về, đọc, rồi mới hỏi. Không pipe thẳng vào shell
- Kết nối VPN, registry riêng, dịch vụ ngoài

## Không tự chạy; chỉ giải thích để user quyết định và tự chạy
- reset, drop, truncate, force; xóa volume, xóa database
- `docker compose down -v`, `docker volume rm`, `docker system prune`
- `git clean`, `git reset --hard`, `git checkout -- .`, `git stash`
- Xóa lock file, upgrade dependency
- Tắt kiểm tra TLS, tắt xác thực để "chạy cho được"

## Không làm
- Kết nối hoặc ghi vào production
- Ghi secrets vào chat, log, tài liệu
- commit, push

## Lệnh migration dễ gây bất ngờ

| Công cụ | Nên dùng ở local | Cẩn thận |
|---|---|---|
| Prisma | `prisma migrate deploy` | `migrate dev` có thể đòi reset và sinh migration; `db push --accept-data-loss`, `migrate reset` |
| TypeORM | `migration:run` | `schema:sync`, `schema:drop`, `synchronize: true` chạy ngay khi app start |
| Sequelize | `db:migrate` | `db:migrate:undo:all`, `sync({ force: true })` |
| Django | `migrate` | `flush`, `makemigrations` sinh file mới |
| Alembic | `upgrade head` | `downgrade`, `revision --autogenerate` |
| Rails | `db:migrate` | `db:setup`, `db:reset`, `db:schema:load`; `db:migrate` ghi lại schema file |
| Laravel | `migrate` | `migrate:fresh`, `migrate:refresh`, `db:wipe` |
| Flyway | `migrate` | `clean`, `repair` |
| Liquibase | `update` | `drop-all`, `rollback` |
| Hibernate / JPA | công cụ migration của dự án | `ddl-auto=create`, `create-drop`, `update` chạy ngay khi app start |
| EF Core | `dotnet ef database update` | `database drop`; `Migrate()` hoặc `EnsureDeleted()` trong lúc start |

Một số app tự migrate lúc khởi động. Tìm các dấu hiệu này **trước** lần start đầu tiên và áp dụng bước 6 cho lần
start đó.
