# Daily Cup - Cơ sở dữ liệu (Sprint 2, DC-20)

Thiết kế tổng thể dự kiến gồm **10 bảng** (sau khi hoàn thiện đủ 4 Sprint). Đến **Sprint 2 (DC-20)** đã triển khai **7 bảng**:
- **3 bảng nền (Sprint 1):** `categories`, `drinks`, `users`
- **4 bảng mới (Sprint 2):** `sizes`, `toppings`, `cart_items`, `cart_item_toppings`

CSDL sử dụng **SQL Server (T-SQL)** với bảng mã `Vietnamese_CI_AS`.

## Các tệp trong thư mục `SQL/`

- `schema.sql`: tạo CSDL `daily_cup`, 7 bảng, các ràng buộc `CHECK`/`UNIQUE`/`FK` và `TRIGGER` nghiệp vụ
- `seed.sql`: dữ liệu mẫu (2 tài khoản, 4 danh mục, 10 đồ uống, 3 size, 5 topping, giỏ hàng mẫu của khách demo)
- `queries.sql`: truy vấn tính giá 1 ly, xem giỏ hàng, tạm tính phí giao, cập nhật/xóa dòng giỏ và lệnh test nhanh ràng buộc
- `ERD_Sprint2.md`: sơ đồ ERD v2 - Sprint 2 (7 bảng)

## Cách chạy

Trong **SQL Server Management Studio (SSMS)**, thực hiện lần lượt:
1. Chọn database `master` trên thanh công cụ.
2. Mở và chạy `schema.sql`.
3. Mở và chạy `seed.sql`.
4. Mở và chạy từng khối trong `queries.sql` để kiểm tra tính giá và giỏ hàng.

> **Lưu ý:** `schema.sql` sẽ xóa CSDL `daily_cup` cũ rồi tạo lại, chỉ chạy trên môi trường thử nghiệm/học tập.

## Quy tắc nghiệp vụ đã cài đặt ở Sprint 2

- **BR-01:** `drinks.name` là `UNIQUE`; `drinks.base_price > 0`. Giá 1 ly = `base_price + surcharge + SUM(topping.price)`.
- **BR-02:** Bảng `sizes` gồm `S` (+0đ), `M` (+6.000đ), `L` (+10.000đ); `surcharge >= 0`.
- **BR-03:** Trigger `TR_cart_item_toppings_check_limit` chặn thêm quá **3 topping** trên mỗi dòng giỏ hàng.
- **BR-04:** Ràng buộc `CHECK (quantity BETWEEN 1 AND 10)` trên `cart_items`.
- **BR-05:** Trigger `TR_cart_items_check_drink_available` chặn thêm món `sold_out`/`hidden` vào giỏ; trigger topping chặn topping có `is_active = 0`.
- **BR-08:** Tính phí giao tạm tính trong `queries.sql` (nhận tại quầy: `0đ`; giao tận nơi: `15.000đ`, miễn phí khi tiền món `>= 150.000đ`).
- **BR-12:** `users.email` là `UNIQUE`; `users.phone` đủ 10 chữ số.
- **BR-13:** `users.role` chỉ nhận `customer` hoặc `admin`.

## Kế hoạch tiếp theo

3 bảng còn lại (`orders`, `order_items`, `order_item_toppings`) sẽ được bổ sung ở **Sprint 3** để hoàn thiện luồng đặt hàng, hủy đơn, lịch sử đơn và lưu snapshot giá (BR-06 đến BR-11).