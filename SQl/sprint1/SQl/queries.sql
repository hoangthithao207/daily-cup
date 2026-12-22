USE daily_cup;
GO

-- 1. Tính giá 1 ly khi chọn size + topping (US-03, BR-01, BR-02)
-- Ví dụ: Trà đào cam sả (45.000) + size L (10.000) + Trân châu đen (5.000) + Thạch đào (7.000) = 67.000
SELECT
    d.id AS drink_id,
    d.name AS drink_name,
    d.base_price,
    s.code AS size_code,
    s.surcharge AS size_surcharge,
    ISNULL(t.topping_total, 0) AS topping_total,
    (d.base_price + s.surcharge + ISNULL(t.topping_total, 0)) AS gia_mot_ly
FROM drinks d
JOIN sizes s ON s.code = 'L'
OUTER APPLY (
    SELECT SUM(tp.price) AS topping_total
    FROM toppings tp
    WHERE tp.id IN (1, 3) AND tp.is_active = 1
) t
WHERE d.id = 1;
GO

-- 2. Xem chi tiết giỏ hàng + thành tiền từng dòng (US-04, US-05, BR-01, BR-02)
DECLARE @user_id INT = 2;

SELECT
    ci.id AS cart_item_id,
    d.name AS drink_name,
    ci.size_code,
    ci.sugar_level,
    ci.ice_level,
    d.base_price,
    s.surcharge AS size_surcharge,
    ISNULL(t.topping_names, N'Không') AS toppings,
    ISNULL(t.topping_total, 0) AS topping_total,
    (d.base_price + s.surcharge + ISNULL(t.topping_total, 0)) AS unit_price,
    ci.quantity,
    (d.base_price + s.surcharge + ISNULL(t.topping_total, 0)) * ci.quantity AS line_total
FROM cart_items ci
JOIN drinks d ON d.id = ci.drink_id
JOIN sizes s ON s.code = ci.size_code
OUTER APPLY (
    SELECT
        STRING_AGG(tp.name, N', ') AS topping_names,
        SUM(tp.price) AS topping_total
    FROM cart_item_toppings cit
    JOIN toppings tp ON tp.id = cit.topping_id
    WHERE cit.cart_item_id = ci.id
) t
WHERE ci.user_id = @user_id
ORDER BY ci.id;
GO

DECLARE @user_id INT = 2;
DECLARE @order_type VARCHAR(10) = 'delivery'; -- 'pickup' hoặc 'delivery'

SELECT
    SUM((d.base_price + s.surcharge + ISNULL(t.topping_total, 0)) * ci.quantity) AS tien_mon,
    CASE
        WHEN @order_type = 'pickup' THEN 0
        WHEN SUM((d.base_price + s.surcharge + ISNULL(t.topping_total, 0)) * ci.quantity) >= 150000 THEN 0
        ELSE 15000
    END AS phi_giao,
    SUM((d.base_price + s.surcharge + ISNULL(t.topping_total, 0)) * ci.quantity)
    + CASE
        WHEN @order_type = 'pickup' THEN 0
        WHEN SUM((d.base_price + s.surcharge + ISNULL(t.topping_total, 0)) * ci.quantity) >= 150000 THEN 0
        ELSE 15000
      END AS tong_thanh_toan
FROM cart_items ci
JOIN drinks d ON d.id = ci.drink_id
JOIN sizes s ON s.code = ci.size_code
OUTER APPLY (
    SELECT SUM(tp.price) AS topping_total
    FROM cart_item_toppings cit
    JOIN toppings tp ON tp.id = cit.topping_id
    WHERE cit.cart_item_id = ci.id
) t
WHERE ci.user_id = @user_id;
GO

UPDATE cart_items
SET quantity = 3
WHERE id = 1 AND user_id = 2;
GO

GO
