---
name: onboarding
description: Dùng khi mới join hoặc tiếp nhận một dự án có sẵn và cần hiểu nhanh dự án giải quyết vấn đề gì, ai dùng, hoạt động ra sao, phần nào rủi ro và nên bắt đầu task nào. Phân tích domain, use case, business rule, glossary, core flow, hotspot từ git log, rồi sinh ONBOARDING.md trong thư mục cá nhân ngoài repo kèm đánh giá readiness trước khi code. Hãy dùng khi người dùng nói "onboarding", "mới vào dự án", "đọc hiểu codebase", "dự án này làm gì", "ramp-up", "nhận bàn giao dự án", "chuẩn bị câu hỏi cho tech lead", "task đầu tiên làm gì", kể cả khi không nói tên skill. Không dùng để cài đặt và chạy dự án (local-setup) hay vẽ kiến trúc chi tiết (architecture-discovery).
---

# Task-driven Onboarding

Môi trường **nghiệp vụ**, bước 1/3: **onboarding** → local-setup → architecture-discovery.

Câu hỏi phải trả lời được: **Dự án này đang giải quyết vấn đề gì và hoạt động như thế nào?**
Ưu tiên nắm bắt nhanh. Chi tiết kỹ thuật chỉ đủ để hiểu nghiệp vụ và chọn được task đầu tiên.

Đọc trước khi bắt đầu:
- [references/principles.md](references/principles.md): nguyên tắc, nhãn bằng chứng, priority, an toàn
- [references/output-location.md](references/output-location.md): nơi lưu tài liệu cá nhân và cách chạy lại

## Mode

- **Standard**: phân tích đầy đủ trong phạm vi module được giao.
- **Triage** (dự án gấp hoặc quá lớn): chỉ viết high-level overview, xếp priority cho từng issue,
  deep-dive sau theo task.

User không nói thì tự chọn: có deadline gấp, từ 3 service hoặc trên khoảng 2.000 file mà chưa có module
được giao → Triage; còn lại → Standard. Báo một câu mode và phạm vi rồi làm tiếp.

## Workflow

### 1. Chuẩn bị nơi lưu
Chạy `sh <skill-dir>/scripts/workspace.sh path <repo>`, báo vị trí, rồi `init`. Đã có `ONBOARDING.md` thì
cập nhật, không viết lại từ đầu. Đọc `NOTES.md` và tài liệu của hai skill kia nếu có.

### 2. Knowledge transfer
Hỏi user một lần, gọn: module hoặc task được giao, deadline, có người hướng dẫn không, có tài liệu ngoài repo không.
Chọn 5–8 câu hợp với dự án từ [references/kt-questions.md](references/kt-questions.md) để user gửi maintainer.
Không có người trả lời thì chuyển sang **self-discovery** ngay, đưa câu hỏi vào Open questions.

### 3. Reconnaissance
Chạy `sh <skill-dir>/scripts/recon.sh <repo>`. Từ danh sách đó đọc theo thứ tự: README và docs → rule cho
AI Agent và CONTRIBUTING → manifest → entry point, route → schema → config mẫu → test. Test và seed
thường mô tả business rule rõ hơn README.

### 4. Hiểu domain
Trả lời bằng ngôn ngữ nghiệp vụ, người không code cũng hiểu:
- Sản phẩm phục vụ ai, giải quyết vấn đề gì, actor nào được làm gì
- Module chính và core use case; use case nào quan trọng nhất (thanh toán, đặt hàng...)
- Business rule: điều kiện, trạng thái, giới hạn; kèm nơi được cài đặt
- Glossary: thuật ngữ nghiệp vụ ↔ tên biến, class, bảng. Từ đồng âm khác nghĩa ghi riêng
- Các bên liên quan: PO, BA, Tech Lead, QA, DevOps (không có bằng chứng thì Unknown)

Có bản local chạy được hoặc môi trường thử do user cung cấp thì dùng thử sản phẩm như người dùng thật;
chưa có thì ghi lại để làm sau local-setup. Không dùng thử trên production.

### 5. Hotspot analysis
Chạy `sh <skill-dir>/scripts/hotspots.sh <repo> ["12 months ago"] [path]`: code churn, bug-fix commit, bus factor.
Kết hợp ghi chú của owner, `TODO/FIXME/HACK`, `CODEOWNERS`. Số liệu là chỉ dấu: churn cao có thể vì tính năng
đang phát triển chứ không phải code xấu, nên đọc vài commit trước khi kết luận. Không dùng số liệu để đánh giá
cá nhân. Shallow clone thì ghi rõ giới hạn, không tự `fetch --unshallow`.

### 6. Vertical slice tracing
Chọn 1–3 core flow (Triage: 1 flow, ở mức module). Lần từ đầu đến cuối:
**UI → API → service → database → async jobs**. Mỗi bước ghi `file:line`, ghi cả nhánh lỗi và transaction
nếu có. Đứt đoạn ở đâu thì nói rõ ở đó, không nối bằng phỏng đoán.

### 7. Sinh `$OUT/ONBOARDING.md`
Theo [assets/ONBOARDING.template.md](assets/ONBOARDING.template.md), đủ mục 0–11. Mục không có dữ liệu ghi
Unknown thay vì xóa. Với Triage, mục 3–7 chỉ cần vài dòng.

Mục kiến trúc, data model và local setup trong file này chỉ là tổng quan. Khi đã có `ARCHITECTURE_DISCOVERY.md`
hoặc `LOCAL_SETUP.md` thì tóm tắt rồi link sang, để không có hai bản mâu thuẫn nhau.

### 8. Readiness assessment
Đánh giá theo phạm vi từng task, kể cả với dự án lớn:

| # | Tiêu chí | Nguồn kiểm tra |
|---|---|---|
| 1 | Build và run được ở local | Definition of Done trong `LOCAL_SETUP.md` |
| 2 | Requirement và acceptance criteria rõ | Ticket, user |
| 3 | Có test hoặc cách verify kết quả | Test suite, kịch bản tay |
| 4 | Blast radius nhỏ, rollback được | Vertical slice, nơi gọi |
| 5 | Không đụng payment, auth, migration, dữ liệu production | Danh sách file dự kiến sửa |

- **Ready**: đủ cả 5. Đề xuất implementation plan.
- **Conditional**: còn thiếu nhưng xử lý được. Nêu phần thiếu và việc cần làm trước.
- **Not ready**: tiêu chí thiếu chưa có cách xử lý, hoặc vi phạm tiêu chí 5 mà owner chưa đồng ý. Chỉ tiếp tục phân tích.

Chưa chạy local-setup thì tiêu chí 1 chưa đạt, kết luận cao nhất là Conditional. Chưa có task thì đề xuất
2–3 task khởi đầu nhỏ và đánh giá từng cái. Chỉ bắt đầu code sau khi user duyệt plan.

### 9. Kết thúc
Tự kiểm bằng script, sửa đến khi `bad=0`:

    sh <skill-dir>/scripts/check-citations.sh <repo> $OUT/ONBOARDING.md

Script chỉ biết dòng có tồn tại, nên vẫn mở lại ngẫu nhiên 5 trích dẫn xem nội dung có đúng không. Quét secret;
`git status` giống lúc đầu.
Báo user: 3 điều cần biết ngay, P0/P1 nếu có, kết quả readiness, câu hỏi cần gửi ai, đường dẫn file.
Gợi ý bước kế tiếp là **local-setup**.

## Guardrails

- Gắn nhãn Verified / Inferred / Unknown
- Giai đoạn onboarding không sửa source code, không cài dependency, không chạy app
- Không truy cập production, không ghi secrets vào docs
- Không commit, push khi chưa được đồng ý
- Tài liệu nằm ngoài source của dự án, trừ khi user chọn publish
- Executive summary đọc được trong 5 phút
