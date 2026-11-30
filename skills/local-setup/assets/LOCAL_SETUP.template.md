# LOCAL SETUP: {{Tên dự án}}

## 0. Metadata
| | |
|---|---|
| Ngày | {{YYYY-MM-DD}} |
| Commit hash / branch | |
| OS, kiến trúc máy | |
| Trạng thái | Done / Blocked ở {{bước}} |

## 1. Chạy nhanh
> Dành cho lần sau, khi máy đã setup. Chỉ gồm lệnh đã chạy thành công.

```
{{lệnh start infra}}
{{lệnh start app}}
```
Truy cập: {{URL}} · Health check: {{URL hoặc lệnh}}

## 2. Prerequisites
| Thành phần | Yêu cầu (nguồn) | Trên máy | Đạt? |
|---|---|---|---|

Quyền đã xin / cần xin:

## 3. Các bước setup
| # | Lệnh | Mục đích | Kết quả | Nhãn |
|---|---|---|---|---|

Khác biệt giữa hướng dẫn của owner, CI và thực tế:

## 4. Biến môi trường
> Chỉ ghi tên. Không ghi giá trị secret.

| Nhóm | Tên biến | Dùng làm gì | Lấy ở đâu | Secret? | Trạng thái |
|---|---|---|---|---|---|

`.env` được git ignore: {{có, bằng cách nào}}

## 5. Local infrastructure
| Dịch vụ | Image, version | Port | Volume | Health check |
|---|---|---|---|---|

## 6. Migration & seed
| | |
|---|---|
| Host / port / database | |
| User xác nhận lúc | |
| Migration đã chạy | |
| Seed đã chạy | |
| Backup | |

## 7. Run & test
| Việc | Lệnh | Kết quả (pass/fail/skip) |
|---|---|---|
| Build | | |
| Start | | |
| Health check | | |
| Unit test | | |
| Integration / E2E | | |
| Core flow đã thử | | |

## 8. Troubleshooting
| Triệu chứng | Nguyên nhân | Cách xử lý |
|---|---|---|

## 9. Thay đổi
### Trong repo (so với `git status` ban đầu)
| File | Loại | Vì sao | Git ignore? |
|---|---|---|---|

### Trên máy
| Thay đổi | Cách hoàn tác |
|---|---|

## 10. Definition of Done
- [ ] App chạy, truy cập được
- [ ] Core flow hoạt động
- [ ] Test đã chạy (ghi rõ pass/fail/skip)
- [ ] Tài liệu đã cập nhật
- [ ] Đã liệt kê file thay đổi

Đang block (nếu có): {{ở đâu, cần ai làm gì}}

<!-- human:start -->
## Ghi chú của bạn

<!-- human:end -->
