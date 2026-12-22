# Daily Cup - Cơ sở dữ liệu (DC-9)

Thư mục `database/` chứa mã SQL và sơ đồ ERD của hệ thống đặt đồ uống Daily Cup.
CSDL dùng **SQL Server**, gồm **10 bảng**, khớp mục 3.4 của báo cáo (Bảng 3.2 và 3.3.1 - 3.3.10).

## Các tệp

| Tệp | Nội dung |
|---|---|
| `schema.sql` | Tạo CSDL `daily_cup`, 10 bảng và ràng buộc |
| `seed.sql` | Dữ liệu mẫu theo giao diện: 2 tài khoản, 4 danh mục, 3 size, 3 topping, 10 đồ uống, 1 đơn mẫu |
| `queries.sql` | 10 truy vấn cho thực đơn, tìm kiếm, giá, đơn hàng, doanh thu |
| `ERD_Daily_Cup.png` | Sơ đồ ERD (ảnh) |
| `erd.mmd` | Mã nguồn Mermaid của ERD, dùng để vẽ lại khi đổi bảng |

## Cách chạy

Mở SQL Server Management Studio (hoặc Visual Studio kết nối SQL Server), rồi chạy lần lượt, mỗi tệp bấm Execute một lần cho cả file:

1. `schema.sql` (chọn CSDL `master` trước khi chạy)
2. `seed.sql`
3. `queries.sql` (để thử)

Kiểm tra: `SELECT name FROM daily_cup.sys.tables;` phải ra đủ 10 bảng.

> Lưu ý: `schema.sql` có lệnh xóa CSDL `daily_cup` cũ rồi tạo lại, nên chỉ chạy trên CSDL thử, không chạy trên CSDL đang có dữ liệu thật.

## Danh sách bảng

`users`, `categories`, `drinks`, `sizes`, `toppings`, `cart_items`, `cart_item_toppings`, `orders`, `order_items`, `order_item_toppings`

## Quy tắc nghiệp vụ

- CSDL kiểm tra: BR-01 (giá món), BR-04 (số lượng 1 đến 10), BR-12 (email duy nhất), BR-14 (không xóa món đã có đơn), BR-11 (đơn lưu sẵn tên và giá lúc đặt).
- Backend kiểm tra: BR-03, BR-05, BR-06, BR-07, BR-08, BR-09, BR-10, BR-13.

## Ghi chú

- Cột `password_hash` chỉ lưu mật khẩu đã băm. Mật khẩu trong `seed.sql` là chuỗi minh họa.
- Tên và giá món trong `seed.sql` lấy từ giao diện của Long (`script.js`).
