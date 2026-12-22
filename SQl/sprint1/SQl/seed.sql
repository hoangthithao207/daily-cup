USE daily_cup;
GO

INSERT INTO users (full_name, email, password_hash, phone, role) VALUES
(N'Admin Daily Cup', N'admin@dailycup.vn', N'hash_admin', '0900000001', 'admin'),
(N'Khách Demo', N'demo@gmail.com', N'hash_123456', '0900000002', 'customer');

INSERT INTO categories (name) VALUES (N'Trà'), (N'Cà phê'), (N'Nước ép'), (N'Đá xay');
INSERT INTO drinks (category_id, name, base_price, image_url) VALUES
(1, N'Trà đào cam sả',   45000, 'images/tra-dao-cam-sa.svg'),
(1, N'Trà sen vàng',     42000, 'images/tra-sen-vang.svg'),
(1, N'Trà vải hoa hồng', 46000, 'images/tra-vai-hoa-hong.svg'),
(2, N'Cà phê sữa đá',    29000, 'images/ca-phe-sua-da.svg'),
(2, N'Bạc xỉu',          32000, 'images/bac-xiu.svg'),
(2, N'Cà phê muối',      39000, 'images/ca-phe-muoi.svg'),
(3, N'Nước cam tươi',    40000, 'images/nuoc-cam-tuoi.svg'),
(3, N'Ép dưa hấu',       38000, 'images/ep-dua-hau.svg'),
(4, N'Sinh tố bơ',       48000, 'images/sinh-to-bo.svg'),
(4, N'Matcha đá xay',    52000, 'images/matcha-da-xay.svg');

-- 4. Sizes (theo ví dụ BR-02 trong báo cáo: S +0đ, M +6.000đ, L +10.000đ)
INSERT INTO sizes (code, surcharge) VALUES
('S', 0),
('M', 6000),
('L', 10000);

-- 5. Toppings
INSERT INTO toppings (name, price, is_active) VALUES
(N'Trân châu đen',  5000, 1),
(N'Trân châu trắng', 6000, 1),
(N'Thạch đào',      7000, 1),
(N'Kem cheese',     10000, 1),
(N'Pudding trứng',  8000, 0); -- ngừng bán để test BR-05

-- 6. Giỏ hàng mẫu của Khách Demo (user_id = 2)
-- Dòng 1: Trà đào cam sả (45k) + size L (10k) + 2 topping (5k + 7k) = 67k x 2 = 134k
-- Dòng 2: Cà phê sữa đá (29k) + size M (6k) = 35k x 1 = 35k
-- => Tổng tiền món = 169k (>= 150k nên phí giao = 0đ theo BR-08)
INSERT INTO cart_items (user_id, drink_id, size_code, sugar_level, ice_level, quantity) VALUES
(2, 1, 'L', N'70%', N'70%', 2),
(2, 4, 'M', N'50%', N'100%', 1);

INSERT INTO cart_item_toppings (cart_item_id, topping_id) VALUES
(1, 1), -- Trân châu đen (5.000đ)
(1, 3); -- Thạch đào (7.000đ)
GO