USE master;
GO

IF DB_ID('daily_cup') IS NOT NULL
BEGIN
    ALTER DATABASE daily_cup SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE daily_cup;
END
GO

CREATE DATABASE daily_cup COLLATE Vietnamese_CI_AS;
GO
USE daily_cup;
GO

/* =========================================================
   1. CÁC BẢNG NỀN TỪ SPRINT 1 (ĐÃ CẬP NHẬT RÀNG BUỘC)
   ========================================================= */
CREATE TABLE categories (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE drinks (
    id INT IDENTITY(1,1) PRIMARY KEY,
    category_id INT NOT NULL,
    name NVARCHAR(100) NOT NULL UNIQUE,                               -- BR-01
    base_price INT NOT NULL,                                          -- BR-01
    image_url VARCHAR(255) NULL,
    status VARCHAR(15) NOT NULL DEFAULT 'available',                  -- BR-05, BR-14
    CONSTRAINT FK_drinks_categories FOREIGN KEY (category_id) REFERENCES categories(id),
    CONSTRAINT CHK_drinks_base_price CHECK (base_price > 0),          -- BR-01
    CONSTRAINT CHK_drinks_status CHECK (status IN ('available', 'sold_out', 'hidden'))
);

CREATE TABLE users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(100) NOT NULL UNIQUE,                              -- BR-12
    password_hash NVARCHAR(255) NOT NULL,                             -- NFR-02
    phone VARCHAR(10) NOT NULL,
    role VARCHAR(10) NOT NULL DEFAULT 'customer',                     -- BR-13
    CONSTRAINT CHK_users_phone CHECK (LEN(phone) = 10 AND phone NOT LIKE '%[^0-9]%'), -- BR-12
    CONSTRAINT CHK_users_role CHECK (role IN ('customer', 'admin'))
);

CREATE TABLE sizes (
    code CHAR(1) PRIMARY KEY,                                         -- S, M, L
    surcharge INT NOT NULL,                                           -- BR-02
    CONSTRAINT CHK_sizes_code CHECK (code IN ('S', 'M', 'L')),
    CONSTRAINT CHK_sizes_surcharge CHECK (surcharge >= 0)             -- BR-02
);

CREATE TABLE toppings (
    id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(50) NOT NULL UNIQUE,
    price INT NOT NULL,
    is_active BIT NOT NULL DEFAULT 1,                                 -- 1: còn bán, 0: ngừng bán
    CONSTRAINT CHK_toppings_price CHECK (price >= 0)
);

CREATE TABLE cart_items (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    drink_id INT NOT NULL,
    size_code CHAR(1) NOT NULL,
    sugar_level NVARCHAR(20) NOT NULL,
    ice_level NVARCHAR(20) NOT NULL,
    quantity INT NOT NULL,
    CONSTRAINT FK_cart_items_users FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT FK_cart_items_drinks FOREIGN KEY (drink_id) REFERENCES drinks(id),
    CONSTRAINT FK_cart_items_sizes FOREIGN KEY (size_code) REFERENCES sizes(code),
    CONSTRAINT CHK_cart_items_quantity CHECK (quantity BETWEEN 1 AND 10) -- BR-04
);

CREATE TABLE cart_item_toppings (
    cart_item_id INT NOT NULL,
    topping_id INT NOT NULL,
    PRIMARY KEY (cart_item_id, topping_id),
    CONSTRAINT FK_cart_item_toppings_cart_items FOREIGN KEY (cart_item_id)
        REFERENCES cart_items(id) ON DELETE CASCADE,
    CONSTRAINT FK_cart_item_toppings_toppings FOREIGN KEY (topping_id)
        REFERENCES toppings(id)
);
GO

-- BR-05: Không cho thêm món hết hàng (sold_out) hoặc ẩn (hidden) vào giỏ hàng
CREATE TRIGGER TR_cart_items_check_drink_available
ON cart_items
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN drinks d ON d.id = i.drink_id
        WHERE d.status <> 'available'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50005, N'Món tạm hết hoặc đã ngừng bán (BR-05).', 1;
    END
END;
GO

-- BR-03: Mỗi dòng trong giỏ tối đa 3 topping & topping phải đang bán (is_active = 1)
CREATE TRIGGER TR_cart_item_toppings_check_limit
ON cart_item_toppings
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN toppings t ON t.id = i.topping_id
        WHERE t.is_active = 0
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50006, N'Topping này đã ngừng bán (BR-05).', 1;
    END

    IF EXISTS (
        SELECT cit.cart_item_id
        FROM cart_item_toppings cit
        JOIN (SELECT DISTINCT cart_item_id FROM inserted) i
            ON i.cart_item_id = cit.cart_item_id
        GROUP BY cit.cart_item_id
        HAVING COUNT(*) > 3
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50003, N'Tối đa 3 topping mỗi ly (BR-03).', 1;
    END
END;
GO