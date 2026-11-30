---
name: local-setup
description: Dùng khi cần setup, build và chạy một dự án có sẵn ở máy local. Đọc source và hướng dẫn của owner, kiểm tra prerequisites, dựng môi trường từng bước (dependencies, .env, database, cache, queue bằng Docker, migration, seed), log lỗi, hỏi trước mọi thay đổi rủi ro, rồi sinh LOCAL_SETUP.md và SETUP_LOG.md trong thư mục cá nhân ngoài repo. Hãy dùng khi người dùng nói "setup dự án", "chạy dự án ở máy mình", "dựng môi trường", "cài đặt local", "clone về rồi làm sao chạy", "không build được", "lỗi khi chạy local", "cấu hình .env", "chạy migration ở local", kể cả khi không nói tên skill. Không dùng để deploy lên server, tạo dự án mới, hay phân tích nghiệp vụ (onboarding) và kiến trúc (architecture-discovery).
---

# Local Environment Setup

Môi trường **vận hành**, bước 2/3: onboarding → **local-setup** → architecture-discovery.

Mục đích: đưa dự án đến trạng thái chạy được ở local, **kiểm chứng được**, và để lại tài liệu cho lần sau.
Vận hành là nền tảng để chạy phần mềm: hệ điều hành, runtime, mạng, container, database.

Đọc trước khi bắt đầu:
- [references/principles.md](references/principles.md): nguyên tắc, nhãn bằng chứng, an toàn
- [references/output-location.md](references/output-location.md): nơi lưu tài liệu cá nhân và cách chạy lại
- [references/risk-gates.md](references/risk-gates.md): việc nào tự làm, việc nào phải hỏi, việc nào không làm

## Workflow

### 0. Chuẩn bị
Chạy `sh <skill-dir>/scripts/workspace.sh path <repo>`, báo vị trí, rồi `init`. Lưu lại `git status --porcelain`
ban đầu để cuối buổi đối chiếu file thay đổi. Đã có `LOCAL_SETUP.md` thì đọc và đi tiếp từ chỗ dở. Có
`ONBOARDING.md` thì lấy core flow để verify ở bước 7.

Tạo `$OUT/SETUP_LOG.md` từ [assets/SETUP_LOG.template.md](assets/SETUP_LOG.template.md) và ghi ngay khi có lỗi,
vì lỗi ghi lại sau thường mất thông tin.

### 1. Tìm hướng dẫn có sẵn
Chạy `sh <skill-dir>/scripts/recon.sh <repo>`. Đọc README, CONTRIBUTING, docs/, Makefile, scripts/.
- Có hướng dẫn của owner thì ưu tiên làm theo.
- Đọc rule cho AI Agent (AGENTS.md, CLAUDE.md): dự án có thể cấm dựng database local, cấm đổi port, cấm đọc thư mục nào.
- Đối chiếu với CI config, vì CI là cách build đang thực sự chạy. Mâu thuẫn thì báo user.
- Không có thì suy ra từ manifest, lock file, Dockerfile, docker-compose.yml, `.env.example`.

### 2. Prerequisites check
Kiểm tra OS, runtime version, package manager, Docker (daemon có chạy không), port, disk. Chỉ đọc, chưa cài gì.
Kiểm cả script start có phụ thuộc OS không (`/proc`, `pkill`, `sh -c`, đường dẫn cứng): dự án có thể chỉ chạy trên Linux.
Liệt kê quyền cần xin: repo, VPN, registry, secrets, database mẫu.

Trình **setup plan**: từng lệnh theo thứ tự, lệnh làm gì, mức rủi ro, phần nào cần user. User duyệt rồi mới chạy.
Duyệt plan không thay cho xác nhận riêng ở bước 6 và các việc thuộc nhóm "hỏi trước".

### 3. Dependencies
Cài đúng runtime và theo lock file; lệnh theo từng package manager ở
[references/stack-commands.md](references/stack-commands.md). Đọc install script (preinstall, postinstall, prepare)
trước khi cài. Không tự upgrade dependency hay xóa lock file. Cài xong, lock file phải không đổi trong `git status`;
nếu đổi thì dừng và báo.

### 4. Environment variables
- Tạo `.env` từ `.env.example`, không ghi đè `.env` đã có.
- **Trước khi có giá trị thật**, xác nhận `.env` được git ignore và không bị track. Chưa ignore thì đề xuất thêm vào
  `.git/info/exclude` (chỉ trên máy này); sửa `.gitignore` là thay đổi của team nên để user quyết định.
- Hỏi từng nhóm biến (database, cache, auth, dịch vụ ngoài...), giải thích biến dùng làm gì và lấy ở đâu.
- Giá trị thường: hỏi qua chat. **Secrets: user tự điền vào file**, AI chỉ kiểm tra đã có hay chưa:

      sh <skill-dir>/scripts/check-env.sh <repo>/.env.example <repo>/.env

  Script chỉ in tên biến và trạng thái. Không `cat`, `grep`, `source` file `.env` để xem giá trị.
- Không có `.env.example`: tìm tên biến trong code (`process.env`, `os.environ`, `System.getenv`, `${VAR}`...).
- Dịch vụ ngoài chưa có key: ưu tiên sandbox, mock, emulator. Không dùng key production.

### 5. Local infrastructure
Dựng database, cache, queue bằng Docker, ưu tiên compose có sẵn của dự án. Đọc compose file trước: bind mount,
privileged, port mở ra ngoài. Kiểm tra port, container và volume đang có để không đụng dự án khác. Port bận thì
hỏi user, không tự tắt tiến trình. Đợi health check thay vì sleep.

Có compose trong repo chưa chắc là được dùng: README hoặc rule có thể chỉ định database dùng chung và cấm dựng cái khác.
Khi đó dịch vụ dùng chung là **không phải local**: không migrate, seed, ghi dữ liệu; chỉ kết nối khi user xác nhận được cấp quyền.

Dự án không có compose và không cấm: đề xuất file đặt ở `$OUT/`, không thêm vào repo. Port bind vào `127.0.0.1`.

### 6. Migration & seed (vùng rủi ro cao)
Dừng lại và làm đủ theo thứ tự:
1. Hiển thị **host, port, database name** đích, đã che user/password; user xác nhận.
2. Host không phải local thì dừng. Lưu ý `localhost` có thể là SSH tunnel hoặc port-forward tới nơi khác:
   xác định tiến trình hoặc container nào đang giữ port.
3. Đọc nội dung migration và seed, nêu lệnh phá hủy (drop, truncate, delete, alter kiểu dữ liệu) và lệnh gọi ra ngoài.
4. Database đã có dữ liệu thì backup và kiểm tra file backup dùng được.
5. Chỉ chạy lệnh tiến tới (apply pending). Không tự chạy reset, drop, truncate, force, xóa volume.

Cẩn thận lệnh "dev" có thể tự đề nghị reset hoặc sinh migration mới, xem
[references/risk-gates.md](references/risk-gates.md).

### 7. Build, run, verify
Build → start → health check → test → thử một core flow. Server chạy nền, đợi bằng health check. Mỗi bước ghi lệnh,
exit code, kết quả thật. Đọc test config trước khi chạy: test có thể xóa dữ liệu hoặc gọi dịch vụ thật.
Phân biệt rõ "process đã start" với "app dùng được". Lúc kết thúc, hỏi user muốn để app chạy hay tắt.

### 8. Xuất tài liệu
Viết `$OUT/LOCAL_SETUP.md` theo [assets/LOCAL_SETUP.template.md](assets/LOCAL_SETUP.template.md): chỉ ghi các bước
đã chạy thành công, theo đúng thứ tự một người mới sẽ làm. So `git status --porcelain` với ban đầu, liệt kê mọi
thay đổi trong repo và trên máy (container, volume, phần mềm đã cài). Gợi ý bước kế tiếp là **architecture-discovery**.

## Xử lý lỗi

- Mọi lỗi ghi vào `$OUT/SETUP_LOG.md`, đã che secrets.
- Lỗi môi trường: được thử sửa trong phạm vi máy local; hỏi trước khi cài phần mềm mức hệ thống.
- Thử tối đa 3 cách **khác nhau** cho một lỗi, mỗi cách dựa trên một giả thuyết. Không được thì dừng và hỏi user,
  kèm điều đã thử và điều đã loại trừ.

## Build error do source code

Dừng hẳn, không tự sửa. Trước khi kết luận lỗi ở source, loại trừ sai runtime, thiếu bước codegen, thiếu biến
môi trường; xem CI ở commit này pass hay fail nếu xem được. Báo cáo:
- Lỗi và root cause (Verified / Inferred)
- Phương án sửa, file bị ảnh hưởng, ước lượng số dòng
- Impact và rủi ro đến codebase
- Phương án không cần sửa code (nếu có)

Chỉ sửa khi user đồng ý. Sửa tối thiểu, không refactor kèm, hiển thị diff. Không commit, không push.

## Guardrails

- Đọc script trước khi chạy (postinstall, setup.sh, Makefile)
- Không dùng thông tin production
- Che secrets trong log, tài liệu và chat
- Không commit, push
- Trong repo chỉ tạo file cần để chạy (như `.env`) và file do build sinh ra; tài liệu để ở `$OUT`

## Definition of Done

- [ ] App chạy, truy cập được
- [ ] Core flow hoạt động
- [ ] Test đã chạy (ghi rõ pass/fail/skip)
- [ ] `LOCAL_SETUP.md`, `SETUP_LOG.md` đã cập nhật
- [ ] Đã liệt kê file thay đổi

Chưa đạt thì ghi rõ đang block ở đâu, cần ai làm gì. Không báo "xong" khi còn ô trống.
