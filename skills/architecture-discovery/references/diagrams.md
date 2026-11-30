# Diagram

Dùng Mermaid vì đọc được trên GitHub, GitLab, IDE và diff được. C4 vẽ bằng `flowchart` có `subgraph`, vì cú pháp
`C4Context` của Mermaid còn thử nghiệm và nhiều nơi không render.

## Quy tắc
- Mỗi diagram trả lời một câu hỏi, khoảng 15 node trở xuống; nhiều hơn thì tách.
- Mũi tên ghi động từ và giao thức: `"đặt hàng, REST/JSON"`.
- Nét liền là Verified; nét đứt `-.->` kèm chữ "Inferred" là suy luận. Unknown không vẽ.
- Sync và async phải phân biệt được: async đi qua node queue.
- Nhãn có dấu ngoặc, dấu `/`, `:` thì đặt trong `"..."`. Id node chỉ dùng chữ không dấu và số.
- Dưới mỗi diagram có bảng: thành phần hoặc quan hệ → bằng chứng `file:line`.

## C4 Context (bắt buộc)
```mermaid
flowchart LR
  user(["Khách hàng"])
  admin(["Quản trị viên"])
  sys["Hệ thống<br/>bán hàng online"]
  pay["Cổng thanh toán<br/>(external)"]
  mail["Email service<br/>(external)"]
  user -->|"đặt hàng, HTTPS"| sys
  admin -->|"quản lý, HTTPS"| sys
  sys -->|"tạo giao dịch, REST"| pay
  pay -->|"kết quả, webhook"| sys
  sys -.->|"gửi mail, SMTP (Inferred)"| mail
```

## C4 Container (bắt buộc)
```mermaid
flowchart TB
  user(["Khách hàng"])
  subgraph sys["Hệ thống"]
    web["Web<br/>Next.js"]
    api["API<br/>NestJS"]
    worker["Worker<br/>Node.js"]
    db[("PostgreSQL")]
    redis[("Redis<br/>cache")]
    mq[["RabbitMQ"]]
  end
  user -->|"HTTPS"| web
  web -->|"REST/JSON"| api
  api -->|"SQL"| db
  api -->|"get/set"| redis
  api -->|"publish order.created"| mq
  mq -->|"consume"| worker
  worker -->|"SQL"| db
```

## C4 Component (module quan trọng)
```mermaid
flowchart LR
  subgraph api["API: module Order"]
    c["OrderController"] --> s["OrderService"]
    s --> r["OrderRepository"]
    s --> p["PaymentPort"]
  end
  r --> db[("orders")]
  p --> pay["Cổng thanh toán"]
```

## Request lifecycle
```mermaid
sequenceDiagram
  actor U as Khách hàng
  participant A as API
  participant D as Database
  participant Q as Queue
  participant W as Worker
  U->>A: POST /orders
  A->>A: auth, validate
  alt hợp lệ
    A->>D: BEGIN, INSERT, COMMIT
    A-)Q: order.created
    A-->>U: 201
    Q-)W: order.created
  else không hợp lệ
    A-->>U: 400
  end
```

## ERD
```mermaid
erDiagram
  USERS ||--o{ ORDERS : places
  ORDERS ||--|{ ORDER_ITEMS : contains
  ORDERS {
    uuid id PK
    uuid user_id FK
    string status
  }
```
Chỉ vẽ entity chính và cột khóa, trạng thái. Trên khoảng 15 bảng thì tách theo domain.

## Deployment
```mermaid
flowchart LR
  dev["Developer"] -->|"push"| ci["CI"]
  ci -->|"build, test, push image"| reg["Registry"]
  subgraph prod["Production"]
    lb["Load balancer"] --> app["App x2"]
    app --> db[("Database")]
  end
  reg -->|"deploy"| app
```
