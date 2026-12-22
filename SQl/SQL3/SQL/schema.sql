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
GO

/* ===== SPRINT 3: ĐƠN HÀNG ===== */
CREATE TABLE orders (
    id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id),
    receive_method VARCHAR(10) NOT NULL CHECK (receive_method IN ('pickup','delivery')),
    address NVARCHAR(255) NULL,
    subtotal INT NOT NULL CHECK (subtotal >= 0),
    delivery_fee INT NOT NULL CHECK (delivery_fee >= 0),
    total AS (subtotal + delivery_fee) PERSISTED,
    status VARCHAR(10) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending','preparing','delivering','completed','cancelled')),
    created_at DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK (receive_method = 'pickup' OR LEN(TRIM(ISNULL(address, N''))) > 0)
);
CREATE TABLE order_items (
    id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    drink_id INT NOT NULL REFERENCES drinks(id),
    drink_name NVARCHAR(100) NOT NULL,            -- snapshot
    size_code CHAR(1) NOT NULL REFERENCES sizes(code),
    sugar_level NVARCHAR(20) NOT NULL,
    ice_level NVARCHAR(20) NOT NULL,
    quantity INT NOT NULL CHECK (quantity BETWEEN 1 AND 10),
    unit_price INT NOT NULL CHECK (unit_price > 0) -- giá 1 ly gồm size + topping
);
CREATE TABLE order_item_toppings (
    order_item_id INT NOT NULL REFERENCES order_items(id) ON DELETE CASCADE,
    topping_id INT NOT NULL REFERENCES toppings(id),
    topping_name NVARCHAR(50) NOT NULL,           -- snapshot
    price INT NOT NULL CHECK (price >= 0),        -- snapshot
    PRIMARY KEY (order_item_id, topping_id)
);
CREATE INDEX IX_cart_items_user ON cart_items(user_id);
CREATE INDEX IX_orders_user ON orders(user_id, created_at DESC);
GO

-- Chỉ cho chuyển trạng thái đúng thứ tự; chỉ hủy khi pending
CREATE TRIGGER TR_orders_status_flow ON orders AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i JOIN deleted d ON d.id = i.id
        WHERE i.status <> d.status AND NOT (
              (d.status = 'pending' AND i.status IN ('preparing','cancelled'))
           OR (d.status = 'preparing' AND i.status =
                 CASE i.receive_method WHEN 'delivery' THEN 'delivering' ELSE 'completed' END)
           OR (d.status = 'delivering' AND i.status = 'completed'))
    )
        THROW 50009, N'Chuyển trạng thái không hợp lệ (BR-09).', 1;
END;
GO

-- Đặt hàng: chuyển toàn bộ giỏ thành đơn trong 1 transaction
CREATE PROCEDURE usp_place_order
    @user_id INT, @receive_method VARCHAR(10), @address NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @receive_method IS NULL OR @receive_method NOT IN ('pickup','delivery')
       OR (@receive_method = 'delivery' AND LEN(TRIM(ISNULL(@address, N''))) = 0)
        THROW 50011, N'Hình thức nhận hoặc địa chỉ không hợp lệ.', 1;

    BEGIN TRAN;
    DECLARE @cart TABLE (id INT PRIMARY KEY);
    INSERT INTO @cart
    SELECT id FROM cart_items WITH (UPDLOCK, HOLDLOCK) WHERE user_id = @user_id;

    IF NOT EXISTS (SELECT 1 FROM @cart)
        THROW 50010, N'Giỏ hàng trống.', 1;
    IF EXISTS (SELECT 1 FROM @cart c JOIN cart_items ci ON ci.id = c.id
               JOIN drinks d ON d.id = ci.drink_id WHERE d.status <> 'available')
        THROW 50005, N'Trong giỏ có món tạm hết hoặc ngừng bán (BR-05).', 1;
    IF EXISTS (SELECT 1 FROM @cart c JOIN cart_item_toppings x ON x.cart_item_id = c.id
               JOIN toppings t ON t.id = x.topping_id WHERE t.is_active = 0)
        THROW 50006, N'Trong giỏ có topping ngừng bán (BR-05).', 1;

    INSERT INTO orders (user_id, receive_method, address, subtotal, delivery_fee)
    VALUES (@user_id, @receive_method,
            CASE WHEN @receive_method = 'delivery' THEN @address END, 0, 0);
    DECLARE @order_id INT = SCOPE_IDENTITY();

    DECLARE @map TABLE (cart_id INT, item_id INT);
    MERGE order_items AS tgt
    USING (
        SELECT ci.id AS cart_id, d.id AS drink_id, d.name, ci.size_code, ci.sugar_level,
               ci.ice_level, ci.quantity,
               d.base_price + s.surcharge + ISNULL((
                   SELECT SUM(t.price) FROM cart_item_toppings x
                   JOIN toppings t ON t.id = x.topping_id
                   WHERE x.cart_item_id = ci.id), 0) AS unit_price
        FROM @cart c
        JOIN cart_items ci ON ci.id = c.id
        JOIN drinks d ON d.id = ci.drink_id
        JOIN sizes s ON s.code = ci.size_code
    ) AS src ON 1 = 0
    WHEN NOT MATCHED THEN
        INSERT (order_id, drink_id, drink_name, size_code, sugar_level, ice_level, quantity, unit_price)
        VALUES (@order_id, src.drink_id, src.name, src.size_code, src.sugar_level,
                src.ice_level, src.quantity, src.unit_price)
    OUTPUT src.cart_id, inserted.id INTO @map;

    INSERT INTO order_item_toppings (order_item_id, topping_id, topping_name, price)
    SELECT m.item_id, t.id, t.name, t.price
    FROM @map m
    JOIN cart_item_toppings x ON x.cart_item_id = m.cart_id
    JOIN toppings t ON t.id = x.topping_id;

    DECLARE @sub INT = (SELECT SUM(unit_price * quantity) FROM order_items WHERE order_id = @order_id);
    UPDATE orders SET subtotal = @sub,
        delivery_fee = CASE WHEN @receive_method = 'delivery' AND @sub < 150000 THEN 15000 ELSE 0 END
    WHERE id = @order_id;

    DELETE ci FROM cart_items ci JOIN @cart c ON c.id = ci.id;
    COMMIT;

    SELECT id, subtotal, delivery_fee, total, status, created_at FROM orders WHERE id = @order_id;
END;
GO
