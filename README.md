# Daily Cup - Cơ sở dữ liệu (Sprint 1, DC-9)

Thiết kế tổng thể dự kiến gồm **10 bảng** (sau khi hoàn thiện đủ 4 Sprint). Ở **Sprint 1 (DC-9)** hiện triển khai và vẽ ERD **3 bảng nền** (`categories`, `drinks`, `users`); các bảng còn lại sẽ bổ sung dần theo từng Sprint.

CSDL dùng SQL Server.

## Các tệp trong thư mục `SQL/`

- `schema.sql`: tạo CSDL `daily_cup` và 3 bảng của Sprint 1
- `seed.sql`: dữ liệu mẫu (2 tài khoản, 4 danh mục, 10 đồ uống)
- `ERD.png`: sơ đồ ERD v1 - Sprint 1 (3 bảng)

## Cách chạy

Trong SQL Server Management Studio, chạy lần lượt `schema.sql` (chọn `master` trước), rồi `seed.sql`.

> `schema.sql` xóa CSDL `daily_cup` cũ rồi tạo lại, chỉ chạy trên CSDL thử.

## Ghi chú

- Khóa chính của cả 3 bảng là `id` kiểu `INT` tự tăng (`IDENTITY`), `email` và tên danh mục là cột `UNIQUE`.
- 7 bảng còn lại (`sizes`, `toppings`, `cart_items`, `cart_item_toppings`, `orders`, `order_items`, `order_item_toppings`) sẽ thêm ở các Sprint sau, bắt đầu từ Sprint 2 (DC-20).
