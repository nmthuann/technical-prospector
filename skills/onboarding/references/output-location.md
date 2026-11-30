# Nơi lưu tài liệu sinh ra

Tài liệu do skill sinh ra là ghi chú cá nhân của người join, không phải tài sản của dự án.
Vì vậy mặc định lưu **ngoài** repo: không làm bẩn `git status`, không lọt vào commit hay Docker image,
không mất khi xóa clone, và dùng chung cho mọi clone/worktree của cùng một repo.

## Ba lựa chọn

| Mode | Vị trí | Khi nào dùng |
|---|---|---|
| **home** (mặc định) | `~/technical-prospector/projects/<project>/` | Gần như mọi trường hợp |
| **repo** | `<repo>/.technical-prospector/`, ẩn bằng `.git/info/exclude` | Cần mở cạnh code, hoặc agent không được ghi ngoài repo |
| **publish** | `<repo>/docs/` | Chỉ khi user nói rõ là team muốn giữ tài liệu này |

Đổi thư mục gốc của mode home bằng biến môi trường `TECHNICAL_PROSPECTOR_HOME`.

Mode repo dùng `.git/info/exclude` chứ không sửa `.gitignore`, vì `.gitignore` là file chung của team.

Rule của dự án có thể bắt agent ghi tài liệu trong repo (ví dụ "mọi report nằm ở `docs/` hoặc `plans/`"). Rule đó
quản lý artifact **của dự án**; ghi chú cá nhân ngoài repo không thuộc phạm vi này. Giữ mode home và báo user một câu
rằng có rule như vậy, để họ biết phải tuân theo khi publish.

## Cách dùng

Chạy script từ thư mục của skill, truyền vào đường dẫn repo cần phân tích:

    sh <skill-dir>/scripts/workspace.sh path <repo>          # chỉ in vị trí, không tạo gì
    sh <skill-dir>/scripts/workspace.sh init <repo>          # tạo, mode home
    sh <skill-dir>/scripts/workspace.sh init <repo> repo     # tạo, mode repo

Script in `OUTPUT=<đường dẫn>`. Trong các skill, `$OUT` là đường dẫn này. Mỗi lệnh shell có thể là
một phiên mới, nên viết đường dẫn thật thay vì trông vào biến.

1. Chạy `path`, báo user một dòng: tài liệu sẽ nằm ở đâu. Không cần chờ xác nhận khi dùng mặc định.
2. Chạy `init`. Nếu đã có `.technical-prospector/` hợp lệ trong repo, script tự dùng lại.
3. Agent bị chặn ghi ngoài repo: đề xuất mode repo, hoặc nhờ user cấp quyền thư mục. Không tự chuyển sang `docs/`.
4. Không chạy được `sh` (Windows thuần): dùng `"C:\Program Files\Git\bin\bash.exe"` thay cho `sh`.

Mode publish: liệt kê file sẽ thêm, chờ user đồng ý, quét lại secret và nhận xét về cá nhân,
rồi mới chép. Không commit thay user.

## Bố cục

    <project>/
    ├── NOTES.md                    của người dùng, AI không sửa
    ├── ONBOARDING.md               skill onboarding
    ├── LOCAL_SETUP.md              skill local-setup
    ├── SETUP_LOG.md                skill local-setup
    ├── ARCHITECTURE_DISCOVERY.md   skill architecture-discovery
    └── architecture/               chỉ khi dự án Large

## Chạy lại

- Đọc tài liệu cũ và commit hash trong Metadata, xem `git diff --stat <hash>..HEAD`, chỉ cập nhật phần bị ảnh hưởng.
  Hash không còn trong lịch sử (rebase, shallow clone) thì kiểm tra lại toàn bộ mục.
- Giữ nguyên từng chữ mọi đoạn nằm giữa `<!-- human:start -->` và `<!-- human:end -->`.
- Đoạn rõ ràng do người viết thêm nhưng không có marker: giữ lại và bọc marker.
- Ghi chú của người mâu thuẫn với code: giữ ghi chú, nêu mâu thuẫn ở Open questions.
- Dùng sửa từng phần, không ghi đè cả file. `SETUP_LOG.md` chỉ ghi nối thêm.
