# ONBOARDING: {{Tên dự án}}

## 0. Metadata
| | |
|---|---|
| Ngày | {{YYYY-MM-DD}} |
| Repo / branch | |
| Commit hash | |
| Mode | Standard / Triage |
| Phạm vi đã phân tích | |
| Phạm vi chưa phân tích | |

Nhãn: **Verified** (có `file:line` hoặc đã chạy) · **Inferred** (suy luận) · **Unknown** (chưa có bằng chứng)

## 1. Executive summary
> Đọc trong 5 phút, không cần biết code.

**Dự án làm gì:** {{giải quyết vấn đề gì, cho ai, bằng cách nào}}

**Tình trạng:** {{đang phát triển / bảo trì / ...; sức khỏe tổng quan và bằng chứng}}

**3 điều cần biết ngay:**
1.
2.
3.

## 2. Domain context
### Actors
| Actor | Mục tiêu | Được làm gì | Nhãn |
|---|---|---|---|

### Core use cases
| # | Use case | Actor | Mức quan trọng, lý do | Nhãn |
|---|---|---|---|---|

### User flow chính
{{Mô tả như đang kể cho người dùng mới}}

### Business rules
| ID | Quy tắc | Nơi cài đặt | Có test? | Nhãn |
|---|---|---|---|---|

### Glossary
| Thuật ngữ | Nghĩa nghiệp vụ | Tên trong code / bảng |
|---|---|---|

### Các bên liên quan
| Vai trò | Ai | Hỏi về việc gì | Nhãn |
|---|---|---|---|

## 3. Architecture overview
> Tổng quan. Chi tiết: `ARCHITECTURE_DISCOVERY.md` (khi đã có).

{{Kiểu kiến trúc, module, integrations}}

```mermaid
flowchart LR
  actor([Actor]) --> app[Ứng dụng]
  app --> db[(Database)]
  app --> ext[Hệ thống ngoài]
```

| Module | Trách nhiệm | Thư mục |
|---|---|---|

## 4. Data model
```mermaid
erDiagram
  ENTITY_A ||--o{ ENTITY_B : has
```

| Entity | Ý nghĩa nghiệp vụ | Định nghĩa tại |
|---|---|---|

## 5. Core flows
### Flow 1: {{tên}}
```mermaid
sequenceDiagram
  actor U as User
  participant UI
  participant API
  participant S as Service
  participant DB
  U->>UI: thao tác
  UI->>API: request
  API->>S: gọi
  S->>DB: đọc/ghi
```

| Bước | Việc xảy ra | file:line | Nhánh lỗi |
|---|---|---|---|

## 6. Local setup & operations
> Chi tiết: `LOCAL_SETUP.md` (khi đã có). Ghi rõ lệnh nào đã chạy thật, lệnh nào chỉ đọc từ tài liệu.

| Việc | Cách làm | Nhãn |
|---|---|---|
| Run | | |
| Test | | |
| CI/CD | | |
| Environments | | |
| Rollback | | |

## 7. Codebase map & conventions
| Thư mục | Nội dung |
|---|---|

- Coding style:
- Git workflow (branch, commit, merge, review):
- Rule cho AI Agent:

## 8. Hotspots & ownership
Khoảng thời gian: {{...}}. Giới hạn dữ liệu: {{shallow clone, squash merge...}}

| File / module | Churn | Bug-fix | Số tác giả | Diễn giải | Owner |
|---|---|---|---|---|---|

## 9. Issues & tech debt
| ID | Priority | Vấn đề | Bằng chứng | Impact | Đề xuất |
|---|---|---|---|---|---|

## 10. Open questions
| # | Câu hỏi | Đã biết / đã tìm ở đâu | Hỏi ai | Chặn việc gì |
|---|---|---|---|---|

## 11. Next steps
### Lộ trình đọc
1.

### Task đầu tiên
| Task | Vì sao phù hợp | File dự kiến | Blast radius |
|---|---|---|---|

### Readiness: {{Ready / Conditional / Not ready}}
| # | Tiêu chí | Đạt? | Bằng chứng / việc cần làm |
|---|---|---|---|
| 1 | Build và run được ở local | | |
| 2 | Requirement và acceptance criteria rõ | | |
| 3 | Có test hoặc cách verify | | |
| 4 | Blast radius nhỏ, rollback được | | |
| 5 | Không đụng payment, auth, migration, dữ liệu production | | |

<!-- human:start -->
## Ghi chú của bạn

<!-- human:end -->
