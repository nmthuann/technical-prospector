# ARCHITECTURE DISCOVERY: {{Tên dự án}}

## Metadata
| | |
|---|---|
| Ngày | {{YYYY-MM-DD}} |
| Repo / branch | |
| Commit hash | |
| Phạm vi | |
| Chưa phân tích | |
| Quy mô | Small / Medium / Large: {{số service, số bảng, cách đếm}} |

Nhãn: **Verified** (`file:line`) · **Inferred** (suy luận) · **Unknown** (chưa có bằng chứng)

## Executive summary
{{Tối đa 1 trang: hệ thống là gì, style, các khối chính, dữ liệu, cách deploy, điều cần cẩn thận nhất}}

## Tài liệu đã đọc
| Tài liệu | Nội dung | Commit cuối | Trạng thái (hiện hành / nghi lỗi thời / chưa đọc) |
|---|---|---|---|

## Tài liệu vs code
| # | Tài liệu nói (nguồn) | Code cho thấy (file:line) | Ảnh hưởng | Cần hỏi |
|---|---|---|---|---|

## Top risks
| ID | Priority | Rủi ro | Bằng chứng | Impact | Đề xuất |
|---|---|---|---|---|---|

<!-- Large: thay mục 1–6 dưới đây bằng C4 Context và bảng link tới architecture/0N-*.md -->

## 1. System Context
### Actors
| Actor | Mục tiêu | Use case chính | Bằng chứng |
|---|---|---|---|

### External systems
| Hệ thống | Mục đích | Giao thức, chiều | Xác thực | Khi nó lỗi | Bằng chứng |
|---|---|---|---|---|---|

### C4 Context
```mermaid
flowchart LR
  user(["Actor"]) -->|"dùng"| sys["Hệ thống"]
```

## 2. System Architecture
### 2.1 Architecture style
{{Style, pattern đi cùng, bằng chứng}}

### 2.2 Applications / services
| Service | Loại | Deploy độc lập? | Entry point | Giao tiếp | Bằng chứng |
|---|---|---|---|---|---|

API Gateway: {{có / không / Unknown}}

### 2.3 C4 Container
```mermaid
flowchart TB
  web["Web"] -->|"REST"| api["API"]
  api --> db[("Database")]
```

### 2.4 Components & modules
| Module | Trách nhiệm | Phụ thuộc vào | Được dùng bởi | Dữ liệu sở hữu | Thư mục |
|---|---|---|---|---|---|

### 2.5 Tech stack
| Lớp | Công nghệ | Phiên bản | Nguồn |
|---|---|---|---|

### 2.6 Communication
| Từ | Đến | Giao thức | Sync / async | Retry, timeout | Bằng chứng |
|---|---|---|---|---|---|

### 2.7 Request lifecycle
#### HTTP request
#### Event / message
#### Webhook
#### Cron job
#### Async job

### 2.8 Change impact
| Sửa ở | Ảnh hưởng đến | Contract ràng buộc | Test bảo vệ | Mức rủi ro |
|---|---|---|---|---|

## 3. Data Architecture
| Thành phần | Hiện trạng | Bằng chứng |
|---|---|---|
| Database | | |
| Schema | | |
| Relationships | | |
| Cache / session | | |
| Message queue | | |
| Object storage | | |
| Migration | | |

### ERD
```mermaid
erDiagram
  ENTITY_A ||--o{ ENTITY_B : has
```

### Data ownership
| Bảng / collection | Module sở hữu | Module khác đọc | Module khác ghi | Bằng chứng |
|---|---|---|---|---|

## 4. Security
| Khía cạnh | Hiện trạng | Bằng chứng | Rủi ro |
|---|---|---|---|
| Authentication | | | |
| Authorization | | | |
| Secrets management | | | |
| Input validation | | | |
| Dữ liệu nhạy cảm | | | |
| CORS, CSRF, rate limit | | | |

### Ma trận quyền
| Chức năng | {{Role A}} | {{Role B}} | Kiểm ở đâu |
|---|---|---|---|

### Endpoint public
| Endpoint | Chủ ý? | Bằng chứng |
|---|---|---|

## 5. Infrastructure & Deployment
| Khía cạnh | Dev | Staging | Production | Bằng chứng |
|---|---|---|---|---|
| Hosting | | | | |
| Database | | | | |
| Logging | | | | |
| Monitoring | | | | |
| Backup | | | | |

### CI/CD pipeline
| Stage | Trigger | Làm gì | Chặn merge/deploy? | Bằng chứng |
|---|---|---|---|---|

Release và rollback:

### Deployment diagram
```mermaid
flowchart LR
  dev["Developer"] --> ci["CI"] --> env["Môi trường"]
```

## 6. Cross-cutting Concerns
| Khía cạnh | Hiện trạng | Bằng chứng |
|---|---|---|
| Performance | | |
| Availability | | |
| Error handling | | |
| Observability | | |

### ADR
| Quyết định | Trạng thái | Lý do | Nguồn |
|---|---|---|---|

### Engineering rules
| Nhóm | Quy tắc | Được ép bởi công cụ? | Nguồn |
|---|---|---|---|
| AI Agent | | | |
| Branch | | | |
| Commit | | | |
| Push, PR | | | |
| Merge | | | |
| Review | | | |

**Checklist trước khi mở PR:**
- [ ]

## Open questions
| # | Câu hỏi | Đã tìm ở đâu | Hỏi ai | Chặn việc gì |
|---|---|---|---|---|

<!-- human:start -->
## Ghi chú của bạn

<!-- human:end -->
