USE daily_cup;
GO

-- Du lieu lay theo giao dien cua Long (script.js, users.json)

-- Tai khoan: demo@gmail.com la tai khoan demo trong users.json (mat khau 123456).
-- Cot password_hash chi luu ban bam, nen day chi la chuoi minh hoa; backend se bam that khi dang ky.
INSERT INTO users (full_name, email, password_hash, phone, role) VALUES
(N'Admin Daily Cup', N'admin@dailycup.vn', N'hash_admin', '0900000001', 'admin'),
(N'Khách Demo', N'demo@gmail.com', N'hash_123456', '0900000002', 'customer');

-- CATS trong script.js (bo "Tat ca" vi do chi la nut loc tren giao dien)
INSERT INTO categories (name) VALUES (N'Trà'), (N'Cà phê'), (N'Nước ép'), (N'Đá xay');

-- SIZES
INSERT INTO sizes (code, surcharge) VALUES ('S', 0), ('M', 6000), ('L', 12000);

-- TOPPINGS
INSERT INTO toppings (name, price) VALUES (N'Trân châu', 8000), (N'Thạch dừa', 7000), (N'Kem cheese', 10000);

-- DRINKS (10 mon, thu tu giong mang DRINKS: id 1 -> 10; category_id: 1 Tra, 2 Ca phe, 3 Nuoc ep, 4 Da xay)
INSERT INTO drinks (category_id, name, base_price, image_url) VALUES
(1, N'Trà đào cam sả',  45000, 'images/tra-dao-cam-sa.svg'),
(1, N'Trà sen vàng',    42000, 'images/tra-sen-vang.svg'),
(1, N'Trà vải hoa hồng',46000, 'images/tra-vai-hoa-hong.svg'),
(2, N'Cà phê sữa đá',   29000, 'images/ca-phe-sua-da.svg'),
(2, N'Bạc xỉu',         32000, 'images/bac-xiu.svg'),
(2, N'Cà phê muối',     39000, 'images/ca-phe-muoi.svg'),
(3, N'Nước cam tươi',   40000, 'images/nuoc-cam-tuoi.svg'),
(3, N'Ép dưa hấu',      38000, 'images/ep-dua-hau.svg'),
(4, N'Sinh tố bơ',      48000, 'images/sinh-to-bo.svg'),
(4, N'Matcha đá xay',   52000, 'images/matcha-da-xay.svg');

-- Muon thu quy tac "mon het hang" (BR-05) thi bo dau -- o dong duoi:
-- UPDATE drinks SET status = 'sold_out' WHERE name = N'Cà phê muối';

-- 1 don mau cua khach demo: 2 ly Tra dao cam sa, size L, them Tran chau + Kem cheese
-- 1 ly = 45.000 + 12.000 (size L) + 8.000 + 10.000 (topping) = 75.000; 2 ly = 150.000 -> mien phi giao (BR-08)
INSERT INTO orders (user_id, order_type, receiver_phone, delivery_address, shipping_fee, total, status, created_at)
VALUES (2, 'delivery', '0900000002', N'12 Nguyễn Trãi, Q.1', 0, 150000, 'completed', '2026-12-10 09:30:00');
INSERT INTO order_items (order_id, drink_id, drink_name, unit_price, size_code, sugar_level, ice_level, quantity)
VALUES (1, 1, N'Trà đào cam sả', 57000, 'L', N'100% đường', N'100% đá', 2);
INSERT INTO order_item_toppings VALUES (1, 1, N'Trân châu', 8000), (1, 3, N'Kem cheese', 10000);
GO