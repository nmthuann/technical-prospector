# Quyết định thiết kế

Những chỗ triển khai khác hoặc cụ thể hơn [mô tả gốc](../references/original-brief.md), và lý do.

## 1. Tài liệu sinh ra nằm ngoài repo

Mô tả gốc ghi vào `docs/` của dự án. Yêu cầu bổ sung: nội dung này thuộc về cá nhân. Đã chọn
`~/technical-prospector/projects/<project>/` làm mặc định.

| Phương án | Vì sao không chọn làm mặc định |
|---|---|
| `<repo>/docs/` | Lẫn với tài liệu của team, dễ bị commit nhầm. Giữ làm mode publish |
| `<repo>/.technical-prospector/` và sửa `.gitignore` | `.gitignore` là file của team |
| `<repo>/.technical-prospector/` và `.git/info/exclude` | Mất khi xóa clone, có thể lọt vào Docker build context. Giữ làm mode repo |
| `.git/` bên trong repo | Khó tìm, công cụ và agent thường chặn |

## 2. Tên thư mục suy từ git remote

Để clone và worktree dùng chung. Credential trong URL bị loại bỏ. Không có remote thì dùng tên thư mục kèm checksum.

## 3. Script viết bằng `sh`

Dự án được phân tích có thể dùng bất kỳ stack nào, không thể giả định có Node hay Python. `git` luôn có, và Git for
Windows kèm sẵn `sh`. Script chỉ làm phần cần chính xác và lặp lại; phần cần suy luận để cho AI.

## 4. Chia sẻ file bằng cách chép

Mỗi zip phải tự đủ khi cài riêng. `shared/` là nguồn, build chép vào từng skill, `--check` phát hiện lệch. Bản chép
được commit để dùng `skills/` trực tiếp mà không cần build.

## 5. Tránh ba tài liệu nói về cùng một thứ

Dàn ý `ONBOARDING.md` gốc có cả kiến trúc, data model và local setup. Giữ đủ mục 0–11 nhưng các mục đó chỉ là tổng
quan, có link sang hai tài liệu kia khi đã tồn tại.

## 6. Readiness được định nghĩa chặt hơn

- Tiêu chí "build và run được" chỉ đạt khi `LOCAL_SETUP.md` đạt Definition of Done, nên chạy onboarding đầu tiên thì
  kết luận cao nhất là Conditional.
- Phân biệt Conditional và Not ready theo việc phần thiếu có cách xử lý hay chưa.

## 7. Secret không đi qua AI

`check-env.sh` chỉ in tên biến có trong file mẫu. Biến ngoài file mẫu chỉ được đếm, vì một dòng secret viết lỗi có thể
bị hiểu nhầm là tên biến.

## 8. Bài học từ lần chạy trên dự án thật (2026-11-30)

| Phát hiện | Đã đưa vào skill |
|---|---|
| Rule AI của dự án bắt ghi tài liệu trong repo | `output-location.md`: rule đó quản lý artifact của dự án, không phải ghi chú cá nhân |
| Rule AI của dự án cho phép tự migrate | `principles.md`: bên chặt hơn thắng |
| Có `compose.yaml` nhưng rule cấm dùng | local-setup: có compose chưa chắc được dùng; dịch vụ dùng chung không phải local |
| Script start chỉ chạy trên Linux | local-setup: kiểm phụ thuộc OS ở bước 2 |
| Quyết định nằm ở `plans/.../decisions.md`, rủi ro đã được owner chấp nhận | `recon.sh` có nhóm ADR; architecture-discovery phải grep trước khi kết luận risk |
| `cat -n a b` đánh số nối tiếp làm lệch số dòng | `check-citations.sh` và lưu ý trong `principles.md` |
| Churn bị tài liệu và code sinh ra chiếm hết | `hotspots.sh` loại `.md`, `.mdc`, `generated/` |
