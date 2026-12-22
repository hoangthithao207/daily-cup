USE daily_cup;
GO

-- Du lieu mau Sprint 1: users, categories, drinks (lay theo giao dien cua Long)
-- Tai khoan: demo@gmail.com la tai khoan demo trong users.json (mat khau 123456).
-- Cot password_hash chi luu ban bam, nen day chi la chuoi minh hoa; backend se bam that khi dang ky.
INSERT INTO users (full_name, email, password_hash, phone, role) VALUES
(N'Admin Daily Cup', N'admin@dailycup.vn', N'hash_admin', '0900000001', 'admin'),
(N'Khách Demo', N'demo@gmail.com', N'hash_123456', '0900000002', 'customer');

-- CATS trong script.js (bo "Tat ca" vi do chi la nut loc tren giao dien)
INSERT INTO categories (name) VALUES (N'Trà'), (N'Cà phê'), (N'Nước ép'), (N'Đá xay');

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
GO

-- Sprint 2: size, topping, giỏ mẫu (giá topping là số minh họa)
INSERT INTO sizes (code, surcharge) VALUES ('S',0), ('M',6000), ('L',10000);
INSERT INTO toppings (name, price) VALUES
(N'Trân châu đen',8000), (N'Trân châu trắng',10000), (N'Thạch trái cây',7000),
(N'Kem cheese',12000), (N'Pudding',10000);
INSERT INTO cart_items (user_id, drink_id, size_code, sugar_level, ice_level, quantity)
VALUES (2, 1, 'M', N'70%', N'50%', 2);
INSERT INTO cart_item_toppings (cart_item_id, topping_id) VALUES (1,1), (1,4);
GO
