# Checklist phân tích 6 mục

Mỗi mục: câu hỏi phải trả lời và nơi tìm bằng chứng. Không trả lời được thì Unknown.

## 1. System Context
- Ai dùng hệ thống: người dùng cuối, admin, hệ thống khác, cron?
- Kết nối ngoài nào: payment, SSO, email, SMS, storage, analytics, AI API?
- Với mỗi kết nối: chiều dữ liệu, giao thức, xác thực, điều gì xảy ra khi nó chết?

Tìm ở: SDK trong manifest, HTTP client, tên biến môi trường dạng `*_URL`, `*_API_KEY`, route webhook, trang đăng nhập, roles.
Có SDK trong manifest chưa đủ để kết luận đang dùng: tìm nơi gọi.

## 2. System Architecture

### Style
- Có bao nhiêu application/service? Deploy chung hay riêng?
- Frontend và backend tách hay cùng process?
- Service giao tiếp bằng REST, gRPC hay message queue? Có API Gateway không?
- Ranh giới module có được ép không (package, lint rule, build), hay chỉ là quy ước thư mục?

| Dấu hiệu | Gợi ý (cần xác nhận thêm) |
|---|---|
| Một artifact deploy, module gọi chéo tự do | Monolith |
| Một artifact, module có interface và dữ liệu riêng | Modular monolith |
| Nhiều artifact, pipeline và database riêng | Microservices |
| Nhiều artifact nhưng chung database, phải deploy cùng lúc | Distributed monolith |
| Function handler, trigger của cloud | Serverless |
| Luồng chính chạy qua event và consumer | Event-driven, đi kèm style khác |

Nhiều thư mục không đồng nghĩa nhiều service: đếm theo đơn vị deploy (Dockerfile, pipeline, manifest hạ tầng).

### Component và module
Trách nhiệm, entry point, phụ thuộc vào, được dùng bởi, dữ liệu sở hữu. Tìm vòng phụ thuộc, và module mà "ai cũng import".

### Tech stack
Phiên bản lấy từ lock file, không từ manifest (manifest chỉ là khoảng). Ghi phiên bản đã hết hỗ trợ nếu xác minh được.

### Communication và request lifecycle
Chọn ít nhất một luồng cho mỗi kiểu khởi phát có trong hệ thống: HTTP request, event, webhook, cron job, async job.
Với mỗi luồng: entry → middleware → auth → validation → business → transaction → side effect → response.
Để ý: timeout, retry, idempotency, thứ tự message, dead letter, xử lý khi lỗi giữa chừng, cron chạy trùng khi có nhiều instance.

### Change impact
Module quan trọng: ai gọi, contract nào bị ràng buộc (API public, event schema, bảng dùng chung), test nào bảo vệ.

## 3. Data Architecture

| Thành phần | Cần biết |
|---|---|
| Database | MySQL, PostgreSQL, MongoDB...? Phiên bản, số instance, replica? |
| Schema | Có những bảng hoặc collection nào? |
| Relationships | Quan hệ giữa các bảng? Khóa ngoại thật hay chỉ quy ước trong code? |
| Data ownership | Module nào ghi bảng nào? Bảng nào nhiều module cùng ghi? |
| Redis | Cache hay session hay lock hay queue? TTL, cách invalidate? |
| Message Queue | RabbitMQ, Kafka...? Topic, producer, consumer? |
| Object Storage | Lưu file ở đâu? Public hay signed URL? |
| Migration | Công cụ, thứ tự, rollback? Chạy lúc nào khi deploy? |

Nguồn ưu tiên: migration và schema file, rồi đến model ORM. Hai nguồn lệch nhau thì ghi nhận.
Không kết nối database nếu user chưa đồng ý; chỉ database local.

## 4. Security
- Authentication: cơ chế, token lưu ở đâu, hết hạn, refresh, logout, SSO
- Authorization: role, permission, kiểm ở tầng nào (gateway, route, service, query)? Có kiểm quyền sở hữu bản ghi không?
- Endpoint không yêu cầu đăng nhập: liệt kê, có chủ ý không?
- Secrets management: nguồn, cách nạp, có secret bị commit không (chỉ ghi vị trí)
- Input validation: ở biên nào, raw query, upload file, render HTML, deserialize, gọi URL do user nhập
- Webhook: có kiểm chữ ký không?
- Dữ liệu nhạy cảm: loại, nơi lưu, mã hóa, có lọt vào log không
- CORS, CSRF, rate limit, security headers

"Không thấy middleware auth" trong repo chưa chắc là thiếu: có thể ở gateway. Ghi Inferred và hỏi.

## 5. Infrastructure & Deployment
- Môi trường: dev, staging, production; khác nhau ở đâu
- Hosting, containerization, orchestration, network, domain, TLS
- CI/CD: từng stage, trigger, ai duyệt, artifact đi đâu, test nào chặn merge
- Release: rolling, blue-green, feature flag? Rollback code và rollback database ra sao?
- Backup: lịch, nơi lưu, đã thử restore chưa
- Logging, monitoring, alerting, tracing

Chỉ đọc file cấu hình. Không đăng nhập cloud console, cluster.

## 6. Cross-cutting Concerns
- Performance: mục tiêu có ghi ở đâu không, index, N+1, cache, pagination, job nặng
- Availability: single point of failure, health check, graceful shutdown, retry, circuit breaker
- Error handling: quy ước lỗi, mã lỗi, lỗi bị nuốt
- Observability: structured log, correlation id, metric
- i18n, timezone, tiền tệ, audit log, feature flag, multi-tenant (nếu có)
- ADR: bảng quyết định, trạng thái, lý do, nguồn. Không có ADR thì tìm trong commit và PR; không thấy thì Unknown
- Engineering rules:

| Nhóm | Câu hỏi |
|---|---|
| AI Agent | AI được làm gì, cấm gì, file nào không được sửa, lệnh nào phải chạy trước khi xong? |
| Branch | Đặt tên, tách từ branch nào, branch nào được bảo vệ? |
| Commit | Convention, ký, hook chạy gì? |
| Push, PR | Template, kích thước, check bắt buộc? |
| Merge | Squash, rebase hay merge commit? Ai được merge? |
| Review | CODEOWNERS, số người duyệt, thời gian phản hồi? |

Branch protection nằm trên server nên thường không thấy trong repo: ghi Unknown và hỏi.
