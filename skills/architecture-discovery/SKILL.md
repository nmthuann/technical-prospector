---
name: architecture-discovery
description: Dùng khi cần architecture discovery cho một codebase có sẵn, đọc tài liệu đi theo dự án và đối chiếu với code để nắm system context, kiến trúc theo C4, request flow, data, security, deployment và cross-cutting concerns. Sinh ARCHITECTURE_DISCOVERY.md kèm diagram trong thư mục cá nhân ngoài repo. Hãy dùng khi người dùng nói "tìm hiểu kiến trúc", "vẽ sơ đồ hệ thống", "reverse engineering", "C4 diagram", "ERD của dự án", "hệ thống có những service nào", "request đi qua đâu", "sửa chỗ này ảnh hưởng đến đâu", "tài liệu kiến trúc có còn đúng không", kể cả khi không nói tên skill. Không dùng để thiết kế hệ thống mới, cài đặt và chạy dự án (local-setup) hay tìm hiểu nghiệp vụ ban đầu (onboarding).
---

# Architecture Discovery

Môi trường **phát triển**, bước 3/3: onboarding → local-setup → **architecture-discovery**.

## Mục đích
Reverse engineering kiến trúc theo hướng top-down từ codebase, để người mới hiểu hệ thống và biết một thay đổi
ảnh hưởng đến đâu. Áp dụng C4 model: **Context và Container là bắt buộc**, Component cho module quan trọng,
Code chỉ khi cần.

Skill này chấp nhận chậm để đúng: đọc tài liệu của dự án trước, rồi kiểm từng khẳng định với code.

Đọc trước khi bắt đầu:
- [references/principles.md](references/principles.md): nguyên tắc, nhãn bằng chứng, priority, an toàn
- [references/output-location.md](references/output-location.md): nơi lưu tài liệu cá nhân và cách chạy lại

## Đầu vào
Tài liệu dự án, source code, config, schema, CI/CD, git log. Có `ONBOARDING.md`, `LOCAL_SETUP.md`, `NOTES.md`
trong `$OUT` thì dùng làm điểm xuất phát, vẫn kiểm lại với commit hiện tại.

## Quy trình

### 1. Chuẩn bị nơi lưu
Chạy `sh <skill-dir>/scripts/workspace.sh path <repo>`, báo vị trí, rồi `init`.

### 2. Reconnaissance
Chạy `sh <skill-dir>/scripts/recon.sh <repo>` để quét cấu trúc repo, tài liệu, dependencies, entry points.

### 3. Đọc tài liệu đi theo dự án
Theo [references/docs-reading.md](references/docs-reading.md): lập danh mục tài liệu, đọc theo thứ tự ưu tiên, rút
ra các khẳng định kiến trúc cần kiểm. Repo không có tài liệu thì ghi "không tìm thấy" kèm phạm vi đã tìm, hỏi user
một lần về tài liệu ngoài repo, rồi đi tiếp từ code.

### 4. Sizing
Đếm deployable services và số bảng, chọn cách xuất file (mục Output). Ghi cách đếm vào Metadata.
Dự án Large: báo user thứ tự phân tích, làm từng service, lưu file sau mỗi mục để không mất việc giữa chừng.

### 5. Phân tích 6 mục
Làm theo thứ tự 1 → 6 bên dưới. Câu hỏi chi tiết và nơi tìm bằng chứng ở
[references/analysis-checklist.md](references/analysis-checklist.md); cách vẽ ở
[references/diagrams.md](references/diagrams.md).

### 6. Verify
Trước khi chốt một open question hay risk, `grep` từ khóa của nó trong toàn bộ docs, plans, ADR: có thể owner đã trả lời
hoặc đã chấp nhận rủi ro đó. Nếu vậy ghi nguồn và "đã chấp nhận", đừng trình bày như phát hiện mới.

Đối chiếu tài liệu với code, ghi mọi mâu thuẫn vào bảng "Tài liệu vs code". Code cho biết hệ thống **đang** làm gì;
tài liệu có thể cho biết hệ thống **nên** làm gì. Không tự phán bên nào đúng: nêu cả hai và hỏi owner.
Mọi node và mũi tên trên diagram phải truy được về bằng chứng. Kiểm trích dẫn bằng
script, sửa đến khi `bad=0`, rồi mở lại ngẫu nhiên 10 trích dẫn xem nội dung có đúng không:

    sh <skill-dir>/scripts/check-citations.sh <repo> $OUT/ARCHITECTURE_DISCOVERY.md $OUT/architecture/*.md

### 7. Xuất tài liệu
Ghi file, quét secret, xác nhận `git status` giống lúc đầu. Tóm tắt cho user: kiến trúc trong 5 câu, top risks,
mâu thuẫn tài liệu – code đáng chú ý, open questions, đường dẫn file.

## Nội dung phân tích

### 1. System Context
Actors, use cases chính, external systems (payment, SSO, email...).
Diagram: C4 Context.

### 2. System Architecture
- Architecture style: monolith, modular monolith, microservices, serverless; kèm pattern đi cùng
  (client-server, event-driven)
- Applications/services: số lượng, FE/BE tách hay không, deploy độc lập không, có API Gateway không
- Components & modules: frontend, backend, worker, trách nhiệm của từng cái
- Tech stack: ngôn ngữ, framework, phiên bản
- Communication: REST, GraphQL, gRPC, message queue; sync/async
- Request lifecycle: từ HTTP request, event, webhook, cron job, async job
- Change impact: module nào phụ thuộc module nào, thay đổi lan đến đâu

Diagram: C4 Container, Component, sequence diagram.

### 3. Data Architecture
Database, schema, entity chính, relationships, data ownership, cache/session, message queue, object storage,
migration. Diagram: ERD.

### 4. Security
Authentication, authorization (roles, permissions), secrets management, input validation, dữ liệu nhạy cảm.
Đây là mô tả từ việc đọc code, không phải pentest: không thử khai thác.

### 5. Infrastructure & Deployment
Môi trường (dev, staging, production), hosting, containerization, CI/CD pipeline, release, rollback, backup,
logging, monitoring. Diagram: deployment diagram.

### 6. Cross-cutting Concerns
- Performance, availability, error handling, observability
- ADR: quyết định đã có và lý do
- Engineering rules: rule cho AI Agent (AGENT.md, AGENTS.md, CLAUDE.md), Git workflow, push code, merge, code review.
  Tóm tắt thành checklist dùng được trước khi mở PR; đánh dấu rule nào được công cụ ép, rule nào chỉ là quy ước.

## Output

Template: [assets/ARCHITECTURE_DISCOVERY.template.md](assets/ARCHITECTURE_DISCOVERY.template.md).

**Small/medium:** một file `$OUT/ARCHITECTURE_DISCOVERY.md`, viết chi tiết đủ 6 mục.

**Large** (từ 3 deployable services, hoặc trên 50 bảng, hoặc một file dài quá khoảng 600 dòng):

    $OUT/ARCHITECTURE_DISCOVERY.md   (index)
    $OUT/architecture/01-system-context.md
    $OUT/architecture/02-system-architecture.md
    $OUT/architecture/03-data-architecture.md
    $OUT/architecture/04-security.md
    $OUT/architecture/05-infrastructure-deployment.md
    $OUT/architecture/06-cross-cutting-concerns.md

File index gồm: metadata (ngày, commit hash, phạm vi), executive summary, C4 Context, danh mục tài liệu đã đọc,
mâu thuẫn tài liệu – code, link đến từng file, top risks (P0–P3), open questions. Mỗi file con dùng đúng mục tương
ứng của template.

## Guardrails

- Gắn nhãn: Verified (`file:line`) / Inferred / Unknown
- Không có bằng chứng thì ghi Unknown, không đoán
- Lý do thiết kế không có trong ADR, commit, PR thì không tự suy diễn
- Read-only với source code, không truy cập production
- Không ghi secrets vào tài liệu
- Chạy lại thì cập nhật phần thay đổi, không ghi đè ghi chú của người
- Tài liệu nằm ngoài source của dự án, trừ khi user chọn publish
