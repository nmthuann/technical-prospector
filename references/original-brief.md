# Mô tả gốc của bộ skill

Bản nguyên văn do chủ dự án cung cấp ngày 2026-11-30. Chỉ để đối chiếu, không sửa.
Khác biệt khi triển khai: xem `docs/design-decisions.md`.

---

1. Hiểu domain → knowledge  domain  → mục đích: hiểu sản phẩm, hiểu dự án này làm gì ? → onboarding SKILKL → mô trường nghiệp vụ
    - Readmore
        
        Mục tiêu là trả lời được câu hỏi: **Dự án này đang giải quyết vấn đề gì và hoạt động như thế nào?**
        
        Mình sẽ tìm hiểu:
        
        - Business domain: Sản phẩm phục vụ ai? Giải quyết vấn đề gì?
        - Các tính năng chính: Hệ thống có những module nào?
        - User flow: Người dùng tương tác với hệ thống ra sao?
        - Kiến trúc tổng thể: Monolith hay Microservices? Frontend, Backend, Database, Cache, Queue...
        - Các bên liên quan: PO, BA, Tech Lead, QA, DevOps.
        
        Mình sẽ chủ động hỏi Tech Lead hoặc người hướng dẫn:
        
        - Module nào quan trọng nhất?
        - Những phần nào đang có nhiều bug hoặc thường xuyên thay đổi?
        - Những quyết định kỹ thuật quan trọng nào mình cần biết?
        - Có tài liệu kiến trúc hoặc tài liệu nghiệp vụ không?
        
        ---
        
        - Dự án giải quyết vấn đề gì, ai dùng, luồng nghiệp vụ nào quan trọng nhất (thanh toán, đặt hàng...).
        - Tự dùng thử sản phẩm như một người dùng thật.
        - Học thuật ngữ nghiệp vụ, vì tên biến và tên bảng thường theo đó.
2. Dựng môi trường chạy được ở máy mình. → môi trường vận hành
    
    Nghiệp vụ: vai trò & lợi ích của phần mềm
    Vận hành: Nền tảng để chạy phần mềm (hđh, mạng,..)
    Phát triển: Phương pháp, kỹ thuật, công nghệ để làm ra phần mềm (mô hình RUP, C#,…)
    
3. Nắm kiến trúc ở mức tổng quan → môi trường phát triển.
    - Readmore
        1. System context: Ai dùng hệ thống, nó kết nối với hệ thống ngoài nào (payment, SSO, email...)
        2. **System Architecture – Bản đồ tổng thể của hệ thống**
            
            Có thể áp dụng Phương pháp vẽ kiến trúc theo 4 tầng: Context, Container, Component, Code
            
            1. Architecture style: Monolith, modular monolith, microservices hay serverless
                - Read more
                    
                    Đầu tiên, cần biết hệ thống đang được xây dựng theo mô hình nào.
                    
                    Ví dụ:
                    
                    - Monolithic Architecture.
                    - Microservices Architecture.
                    - Modular Monolith.
                    - Client-Server Architecture.
                    - Event-Driven Architecture.
                    
                    Bạn cần trả lời được:
                    
                    - Dự án có bao nhiêu application/service?
                    - Frontend và Backend được tách riêng hay không?
                    - Có những service nào?
                    - Các service có chạy độc lập không?
                    - Service giao tiếp với nhau bằng REST API, gRPC hay Message Queue?
                    - Có API Gateway không?
                    
                    ⇒ dựng được sơ đồ đơn giản
                    
            2. **Component & Module – Các thành phần trong dự án  - Frontend, backend, worker, các module chính và trách nhiệm của từng cái**
            3. Tech stack, công nghệ áp dụng
            4. Communication - **Request Flow – Luồng xử lý dữ liệu, cách thức giao tiếp tương tác trong dự án.**
                - Mô tả: Request Lifecycle, có thể  phát từ một nguồn sự kiện, webhook, cron job, một tiến trình bất đồng bộ
        3. **Data Architecture – Kiến trúc dữ liệu - Mục tiêu: Database nào, entity chính, cache, file storage, module nào sở hữu dữ liệu nào**
            
            
            | Thành phần | Cần biết |
            | --- | --- |
            | Database | MySQL, PostgreSQL, MongoDB...? |
            | Schema | Có những bảng hoặc collection nào? |
            | Relationships | Quan hệ giữa các bảng? |
            | Redis | Dùng để cache hay lưu session? |
            | Message Queue | RabbitMQ, Kafka...? |
            | Object Storage | Lưu file ở đâu? |
            | Migration | Quản lý thay đổi database thế nào? |
        4. Security → Authentication, authorization
        5. **Infrastructure & Deployment – Hạ tầng và triển khai**
        6. **Cross-cutting Concerns – Những vấn đề xuyên suốt hệ thống - Yêu cầu về performance, availability; vì sao chọn thiết kế này (ADR) - Các vấn đề về RULE cho AI Agent, push code, quy luật merge và review code.**

---

**SKILL: onboarding**

- Read more
    
    ```markdown
    ---
    name: onboarding
    description: Dùng khi join một dự án và cần codebase comprehension, hiểu domain, kiến trúc, runtime flow để ramp-up nhanh và làm được task đầu tiên.
    ---
    
    # Task-driven Onboarding
    
    ## Mode
    - Standard: phân tích đầy đủ trong phạm vi module được giao.
    - Triage (dự án gấp hoặc quá lớn): chỉ viết high-level overview,
      xếp priority cho từng issue, deep-dive sau theo task.
    
    ## Workflow
    1. Knowledge transfer: chuẩn bị câu hỏi cho maintainer.
       Không có người trả lời thì chuyển sang self-discovery.
    2. Reconnaissance: tech stack, dependencies, entry points,
       configuration, database schema, tài liệu.
    3. Hotspot analysis: git log, code churn, bug-fix commits,
       bus factor, ghi chú của owner.
    4. Vertical slice tracing: UI → API → service → database → async jobs.
    5. Sinh file docs/ONBOARDING.md.
    6. Readiness assessment cho coding.
    
    ## Dàn ý docs/ONBOARDING.md
    0. Metadata: ngày, commit hash, mode, phạm vi đã phân tích
    1. Executive summary: dự án làm gì, tình trạng, 3 điều cần biết ngay
    2. Domain context: actors, core use cases, business rules, glossary
    3. Architecture overview: system context, modules, integrations (diagram)
    4. Data model: entities chính, quan hệ (ERD)
    5. Core flows: sequence diagram, file:line
    6. Local setup & operations: run, test, CI/CD, environments, rollback
    7. Codebase map & conventions: cấu trúc, coding style, Git workflow
    8. Hotspots & ownership
    9. Issues & tech debt: bằng chứng, impact, priority, đề xuất
    10. Open questions: cần hỏi ai
    11. Next steps: lộ trình đọc, task đầu tiên, kết quả readiness
    
    ## Priority
    - P0: nguy cơ mất dữ liệu, lỗ hổng bảo mật, hỏng production
    - P1: ảnh hưởng core flow hoặc chặn task hiện tại
    - P2: tech debt làm chậm phát triển
    - P3: cải thiện nhỏ
    
    ## Readiness assessment
    Kiểm tra:
    - Build và run được ở local
    - Requirement và acceptance criteria rõ
    - Có test hoặc cách verify kết quả
    - Blast radius nhỏ, rollback được
    - Không đụng payment, auth, migration hoặc dữ liệu production
    
    Kết luận:
    - Ready: đủ cả 5, đề xuất implementation plan
    - Conditional: nêu phần thiếu và việc cần làm trước
    - Not ready: chỉ tiếp tục phân tích
    
    Đánh giá cả với dự án lớn, theo phạm vi từng task.
    Chỉ bắt đầu code sau khi người dùng duyệt plan.
    
    ## Guardrails
    - Gắn nhãn: Verified / Inferred / Unknown
    - Giai đoạn onboarding không sửa source code
    - Không truy cập production, không ghi secrets vào docs
    - Không commit, push khi chưa được đồng ý
    - Executive summary đọc được trong 5 phút
    ```
    

---

SKILL:  **Architecture Discovery** 

- Read more
    1. System context: Ai dùng hệ thống, nó kết nối với hệ thống ngoài nào (payment, SSO, email...)
    2. **System Architecture – Bản đồ tổng thể của hệ thống**
        
        Có thể áp dụng Phương pháp vẽ kiến trúc theo 4 tầng: Context, Container, Component, Code
        
        1. Architecture style: Monolith, modular monolith, microservices hay serverless
            - Read more
                
                Đầu tiên, cần biết hệ thống đang được xây dựng theo mô hình nào.
                
                Ví dụ:
                
                - Monolithic Architecture.
                - Microservices Architecture.
                - Modular Monolith.
                - Client-Server Architecture.
                - Event-Driven Architecture.
                
                Bạn cần trả lời được:
                
                - Dự án có bao nhiêu application/service?
                - Frontend và Backend được tách riêng hay không?
                - Có những service nào?
                - Các service có chạy độc lập không?
                - Service giao tiếp với nhau bằng REST API, gRPC hay Message Queue?
                - Có API Gateway không?
                
                ⇒ dựng được sơ đồ đơn giản
                
        2. **Component & Module – Các thành phần trong dự án  - Frontend, backend, worker, các module chính và trách nhiệm của từng cái**
        3. Tech stack, công nghệ áp dụng
        4. Communication - **Request Flow – Luồng xử lý dữ liệu, cách thức giao tiếp tương tác trong dự án.**
            - Mô tả: Request Lifecycle, có thể  phát từ một nguồn sự kiện, webhook, cron job, một tiến trình bất đồng bộ
    3. **Data Architecture – Kiến trúc dữ liệu - Mục tiêu: Database nào, entity chính, cache, file storage, module nào sở hữu dữ liệu nào**
        
        
        | Thành phần | Cần biết |
        | --- | --- |
        | Database | MySQL, PostgreSQL, MongoDB...? |
        | Schema | Có những bảng hoặc collection nào? |
        | Relationships | Quan hệ giữa các bảng? |
        | Redis | Dùng để cache hay lưu session? |
        | Message Queue | RabbitMQ, Kafka...? |
        | Object Storage | Lưu file ở đâu? |
        | Migration | Quản lý thay đổi database thế nào? |
    4. Security → Authentication, authorization
    5. **Infrastructure & Deployment – Hạ tầng và triển khai**
    6. **Cross-cutting Concerns – Những vấn đề xuyên suốt hệ thống - Yêu cầu về performance, availability; vì sao chọn thiết kế này (ADR) - Các vấn đề về RULE cho AI Agent, push code, quy luật merge và review code.**
- SKILL.md
    
    ```markdown
    ---
    name: architecture-discovery
    description: Dùng khi cần architecture discovery cho một codebase có sẵn, nắm system context, kiến trúc, data, security, deployment, cross-cutting concerns. Sinh tài liệu ARCHITECTURE_DISCOVERY.md.
    ---
    
    # Architecture Discovery
    
    ## Mục đích
    Reverse engineering kiến trúc theo hướng top-down từ codebase,
    để người mới hiểu hệ thống và biết một thay đổi ảnh hưởng đến đâu.
    Áp dụng C4 model: Context và Container là bắt buộc,
    Component cho module quan trọng, Code chỉ khi cần.
    
    ## Đầu vào
    Source code, tài liệu, config, schema, CI/CD, git log.
    
    ## Quy trình
    1. Reconnaissance: quét cấu trúc repo, dependencies, entry points.
    2. Sizing: xác định quy mô và cách xuất file.
    3. Phân tích 6 mục bên dưới.
    4. Verify: đối chiếu tài liệu với code, ghi lại mâu thuẫn.
    5. Xuất tài liệu, tóm tắt và liệt kê open questions.
    
    ## Nội dung phân tích
    
    ### 1. System Context
    Actors, use cases chính, external systems (payment, SSO, email...).
    Diagram: C4 Context.
    
    ### 2. System Architecture
    - Architecture style: monolith, modular monolith, microservices,
      serverless; kèm pattern đi cùng (client-server, event-driven)
    - Applications/services: số lượng, FE/BE tách hay không,
      deploy độc lập không, có API Gateway không
    - Components & modules: frontend, backend, worker, trách nhiệm
    - Tech stack: ngôn ngữ, framework, phiên bản
    - Communication: REST, GraphQL, gRPC, message queue; sync/async
    - Request lifecycle: từ HTTP request, event, webhook,
      cron job, async job
    Diagram: C4 Container, Component, sequence diagram.
    
    ### 3. Data Architecture
    Database, schema, entity chính, relationships, data ownership,
    cache/session, message queue, object storage, migration.
    Diagram: ERD.
    
    ### 4. Security
    Authentication, authorization (roles, permissions),
    secrets management, input validation, dữ liệu nhạy cảm.
    
    ### 5. Infrastructure & Deployment
    Môi trường (dev, staging, production), hosting, containerization,
    CI/CD pipeline, release, rollback, backup, logging, monitoring.
    Diagram: deployment diagram.
    
    ### 6. Cross-cutting Concerns
    - Performance, availability, error handling, observability
    - ADR: quyết định đã có và lý do
    - Engineering rules: rule cho AI Agent (AGENT.md, CLAUDE.md),
      Git workflow, merge, code review
    
    ## Output
    Small/medium: một file docs/ARCHITECTURE_DISCOVERY.md, viết chi tiết.
    
    Large (khi có từ 3 deployable services, hoặc trên 50 bảng,
    hoặc một file dài quá khoảng 600 dòng):
    
        docs/ARCHITECTURE_DISCOVERY.md   (index)
        docs/architecture/01-system-context.md
        docs/architecture/02-system-architecture.md
        docs/architecture/03-data-architecture.md
        docs/architecture/04-security.md
        docs/architecture/05-infrastructure-deployment.md
        docs/architecture/06-cross-cutting-concerns.md
    
    File index gồm: metadata (ngày, commit hash, phạm vi),
    executive summary, C4 Context, link đến từng file,
    top risks (P0–P3), open questions.
    
    ## Guardrails
    - Gắn nhãn: Verified (file:line) / Inferred / Unknown
    - Không có bằng chứng thì ghi Unknown, không đoán
    - Lý do thiết kế không có trong ADR, commit, PR thì không tự suy diễn
    - Read-only với source code, không truy cập production
    - Không ghi secrets vào tài liệu
    - Chạy lại thì cập nhật phần thay đổi, không ghi đè ghi chú của người
    ```
    

---

SKILL: Local Setup

- Readmore
    
    ```markdown
    ---
    name: local-setup
    description: Dùng khi cần setup, build và chạy một dự án có sẵn ở máy local. AI đọc source, dựng môi trường từng bước, log lỗi, hỏi trước mọi thay đổi rủi ro.
    ---
    
    # Local Environment Setup
    
    ## Mục đích
    Đưa dự án đến trạng thái chạy được ở local, kiểm chứng được,
    và để lại tài liệu cho người sau.
    
    ## Workflow
    
    ### 1. Tìm hướng dẫn có sẵn
    README, CONTRIBUTING, docs/, Makefile, scripts/.
    Có hướng dẫn của owner thì ưu tiên làm theo.
    Đối chiếu với CI config; nếu mâu thuẫn thì báo user.
    Không có thì suy ra từ manifest, lock file, Dockerfile,
    docker-compose.yml, .env.example.
    
    ### 2. Prerequisites check
    OS, runtime version, package manager, Docker, port, disk.
    Liệt kê quyền cần xin: repo, VPN, registry, secrets, database mẫu.
    Trình setup plan, user duyệt rồi mới chạy.
    
    ### 3. Dependencies
    Cài đúng runtime và theo lock file.
    Không tự upgrade dependency hay xóa lock file.
    
    ### 4. Environment variables
    Tạo .env từ .env.example, không ghi đè .env đã có.
    Hỏi từng nhóm biến, giải thích biến dùng làm gì, lấy ở đâu.
    Giá trị thường: hỏi qua chat.
    Secrets: user tự điền vào file, AI chỉ kiểm tra đã có hay chưa.
    Xác nhận .env nằm trong .gitignore.
    
    ### 5. Local infrastructure
    Dựng database, cache, queue bằng Docker.
    Kiểm tra port và volume đang có, đợi health check.
    
    ### 6. Migration & seed (vùng rủi ro cao)
    - Hiển thị host, database name đích; user xác nhận
    - Đọc nội dung migration và seed trước khi chạy
    - Backup nếu database đã có dữ liệu
    - Không tự chạy reset, drop, truncate, force, xóa volume
    - Host không phải local thì dừng
    
    ### 7. Build, run, verify
    Build, start, health check, test, thử một core flow.
    
    ## Xử lý lỗi
    - Mọi lỗi ghi vào docs/SETUP_LOG.md
    - Lỗi môi trường: được thử sửa trong phạm vi máy local,
      hỏi trước khi cài phần mềm mức hệ thống
    - Thử tối đa 3 cách, không được thì dừng và hỏi user
    
    ## Build error do source code
    Dừng hẳn, không tự sửa. Báo cáo:
    - Lỗi và root cause (Verified / Inferred)
    - Phương án sửa, file bị ảnh hưởng, ước lượng số dòng
    - Impact và rủi ro đến codebase
    - Phương án không cần sửa code (nếu có)
    Chỉ sửa khi user đồng ý. Sửa tối thiểu, không refactor kèm,
    hiển thị diff. Không commit, không push.
    
    ## Output
    - docs/LOCAL_SETUP.md: prerequisites, các bước chạy được,
      tên biến môi trường, lệnh run/test, troubleshooting
    - docs/SETUP_LOG.md: thời điểm, lệnh, lỗi, nguyên nhân,
      cách xử lý, trạng thái
    - Danh sách file đã thay đổi
    
    ## Guardrails
    - Đọc script trước khi chạy (postinstall, setup.sh, Makefile)
    - Không dùng thông tin production
    - Che secrets trong log
    - Không commit, push
    
    ## Definition of Done
    App chạy, truy cập được, core flow hoạt động, test đã chạy
    (ghi rõ pass/fail), tài liệu đã cập nhật.
    Chưa đạt thì ghi rõ đang block ở đâu.
    ```
    

---

# **Một số nguyên tắc mình luôn tuân thủ**

1. **Don't change what you don't understand:** Đừng tùy tiện sửa code khi chưa hiểu tác động.
2. **Read before write:** Đọc code hiện tại trước khi nghĩ đến việc viết code mới.
3. **Ask smart questions:** Tự tìm hiểu trước, nhưng đừng ngại hỏi khi bị blocker.
4. **Understand before optimizing:** Đừng vội refactor hoặc tối ưu khi chưa hiểu tại sao code được viết như vậy.
5. **Small changes, frequent feedback:** Ưu tiên những thay đổi nhỏ, dễ review và dễ rollback.

**Quan điểm của mình:** Một developer mới join dự án lớn không cần chứng minh mình code giỏi ngay lập tức. Điều cần chứng minh trước tiên là mình có khả năng hiểu một hệ thống phức tạp, làm việc theo quy trình và tạo ra những thay đổi an toàn.
