# Câu hỏi knowledge transfer

Chọn 5–8 câu đáng hỏi nhất. Đọc code trước, bỏ câu mà repo đã trả lời, và viết lại câu còn lại với ngữ cảnh cụ thể.

- Chưa tốt: "Module order hoạt động thế nào?"
- Tốt: "Em thấy `OrderService.cancel` hoàn tiền trước khi đổi trạng thái (`src/order/service.ts:88`).
  Đây là chủ ý để tránh đơn treo, hay là nợ kỹ thuật?"

## Tech Lead / người hướng dẫn
1. Module nào quan trọng nhất? Hỏng thì ai bị ảnh hưởng đầu tiên?
2. Phần nào đang có nhiều bug hoặc thường xuyên thay đổi?
3. Những quyết định kỹ thuật quan trọng nào cần biết? Có điều gì "trông sai nhưng cố ý"?
4. Có tài liệu kiến trúc hoặc nghiệp vụ không? Phần nào đã lỗi thời?
5. Vùng nào không nên đụng khi chưa hỏi? Ai là người duyệt?
6. Sự cố lớn gần nhất là gì, nguyên nhân gốc đã xử lý chưa?
7. Task đầu tiên phù hợp là gì?

## PO / BA
1. Người dùng chính là ai? Họ đo thành công bằng gì?
2. Luồng nào mang lại giá trị hoặc doanh thu lớn nhất?
3. Quy tắc nghiệp vụ nào hay bị hiểu sai?
4. Thuật ngữ nào trong team dùng khác nghĩa thông thường?
5. Ba tháng tới ưu tiên gì, phần nào sắp bỏ?

## QA
1. Test tự động phủ phần nào, phần nào vẫn test tay?
2. Test nào hay flaky? Dữ liệu test lấy ở đâu?
3. Regression hay xảy ra ở đâu?

## DevOps
1. Có những môi trường nào, ai được deploy?
2. Rollback thế nào, lần gần nhất mất bao lâu?
3. Cần xin quyền gì (repo, VPN, registry, secrets)?
4. Cảnh báo và log xem ở đâu?

## Không có ai trả lời: self-discovery

| Câu hỏi | Nguồn thay thế |
|---|---|
| Module quan trọng nhất | Nơi được import nhiều nhất, route chính, bảng có nhiều khóa ngoại trỏ tới |
| Phần hay lỗi | `hotspots.sh`, commit revert/hotfix, test bị skip |
| Quyết định kỹ thuật | ADR, commit message dài, mô tả PR, changelog |
| Business rule | Test, validation, enum trạng thái, constraint trong schema, thông báo lỗi |
| Owner | CODEOWNERS, tác giả gần đây (Inferred) |
