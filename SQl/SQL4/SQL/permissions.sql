-- Phân quyền CSDL: chạy sau schema.sql (chạy lại mỗi khi tạo lại DB)
USE master;
GO
-- ĐỔI MẬT KHẨU trước khi chạy, và dùng đúng mật khẩu đó trong api/.env
IF SUSER_ID('dc_api_login') IS NULL
    CREATE LOGIN dc_api_login WITH PASSWORD = N'DoiMatKhau_Aa1!';
GO
USE daily_cup;
GO
CREATE USER dc_api FOR LOGIN dc_api_login;
CREATE ROLE dc_api_role;
CREATE ROLE dc_report_role;
ALTER ROLE dc_api_role ADD MEMBER dc_api;
GO
-- API: chỉ cấp đúng quyền cần dùng
GRANT SELECT ON categories TO dc_api_role;
GRANT SELECT ON users TO dc_api_role;
GRANT SELECT, INSERT, UPDATE ON drinks TO dc_api_role;
DENY DELETE ON drinks TO dc_api_role;                 -- BR-14: ẩn, không xóa
GRANT SELECT ON orders TO dc_api_role;
GRANT UPDATE (status) ON orders TO dc_api_role;       -- không sửa được tiền
GRANT SELECT ON order_items TO dc_api_role;
GRANT SELECT ON order_item_toppings TO dc_api_role;
GRANT EXECUTE ON usp_place_order TO dc_api_role;

-- Xem báo cáo: chỉ đọc đơn hàng, không thấy bảng users
GRANT SELECT ON orders TO dc_report_role;
GRANT SELECT ON order_items TO dc_report_role;
GRANT SELECT ON order_item_toppings TO dc_report_role;
GO
