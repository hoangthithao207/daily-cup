# Daily Cup - Cơ sở dữ liệu (Sprint 1)

Khung cơ sở dữ liệu SQL Server cho ứng dụng đặt đồ uống Daily Cup: 10 bảng và dữ liệu mẫu.

## Các tệp

- `schema.sql`: tạo CSDL `daily_cup` và 10 bảng
- `seed.sql`: dữ liệu mẫu (danh mục, đồ uống, size, topping, tài khoản demo)
- `ERD_Daily_Cup.png`: sơ đồ ERD

## Cách chạy

Trong SQL Server Management Studio, chạy lần lượt `schema.sql` (chọn `master` trước), rồi `seed.sql`.

> `schema.sql` xóa CSDL `daily_cup` cũ rồi tạo lại, chỉ chạy trên CSDL thử.
