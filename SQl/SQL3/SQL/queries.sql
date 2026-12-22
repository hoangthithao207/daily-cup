USE daily_cup;
GO
-- Đặt đơn từ giỏ mẫu (chạy trước các truy vấn đơn hàng)
EXEC usp_place_order @user_id = 2, @receive_method = 'delivery', @address = N'1 Đường Mẫu';
GO

-- 1. Thuc don theo danh muc (US-01)
SELECT d.name, d.base_price, d.status
FROM drinks d JOIN categories c ON c.id = d.category_id
WHERE c.name = N'Trà' AND d.status <> 'hidden';

-- 2. Tim kiem theo ten (US-02)
SELECT name, base_price FROM drinks WHERE name LIKE N'%đào%';

-- 3. Gia 1 ly = gia co ban + phu thu size (US-03)
SELECT d.name, d.base_price + s.surcharge AS gia_ly
FROM drinks d, sizes s
WHERE d.id = 1 AND s.code = 'L';

-- 4. Lich su don cua khach (US-09)
SELECT id, total, status, created_at
FROM orders WHERE user_id = 2 ORDER BY created_at DESC;

-- 5. Chi tiet don (chi xem don cua chinh minh - BR-13)
SELECT oi.drink_name, oi.size_code, oi.quantity, oi.unit_price
FROM orders o JOIN order_items oi ON oi.order_id = o.id
WHERE o.id = 1 AND o.user_id = 2;

-- 6. Huy don khi con "pending" (US-08, BR-10)
UPDATE orders SET status = 'cancelled' WHERE id = 1 AND user_id = 2 AND status = 'pending';

-- 7. Admin xem don cho xac nhan (US-11)
SELECT id, user_id, total, created_at FROM orders WHERE status = 'pending';

-- 8. Admin chuyen sang buoc tiep theo (US-11, BR-09)
UPDATE orders SET status = 'preparing' WHERE id = 1 AND status = 'pending';

-- 9. Doanh thu theo ngay, chi tinh don hoan thanh (US-12)
SELECT CAST(created_at AS DATE) AS ngay, COUNT(*) AS so_don, SUM(total) AS doanh_thu
FROM orders WHERE status = 'completed' GROUP BY CAST(created_at AS DATE);

-- 10. Danh dau het hang thay vi xoa (US-10, BR-14)
UPDATE drinks SET status = 'sold_out' WHERE id = 3;
GO