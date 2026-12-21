-- Daily Cup - schema.sql (SQL Server)
-- Chay trong SSMS hoac Visual Studio (SQL Server Object Explorer).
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

CREATE TABLE users (
  id INT IDENTITY(1,1) PRIMARY KEY,
  full_name NVARCHAR(100) NOT NULL,
  email NVARCHAR(100) NOT NULL UNIQUE,          -- BR-12
  password_hash NVARCHAR(255) NOT NULL,
  phone VARCHAR(10) NOT NULL,
  role VARCHAR(10) NOT NULL DEFAULT 'customer'
);

CREATE TABLE categories (
  id INT IDENTITY(1,1) PRIMARY KEY,
  name NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE drinks (
  id INT IDENTITY(1,1) PRIMARY KEY,
  category_id INT NOT NULL,
  name NVARCHAR(100) NOT NULL UNIQUE,           -- BR-01
  base_price INT NOT NULL CHECK (base_price > 0),  -- BR-01
  image_url VARCHAR(255),
  status VARCHAR(15) NOT NULL DEFAULT 'available',  -- available / sold_out / hidden
  FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE sizes (
  code CHAR(1) PRIMARY KEY,                    -- S, M, L
  surcharge INT NOT NULL CHECK (surcharge >= 0)
);

CREATE TABLE toppings (
  id INT IDENTITY(1,1) PRIMARY KEY,
  name NVARCHAR(50) NOT NULL UNIQUE,
  price INT NOT NULL CHECK (price >= 0),
  is_active BIT NOT NULL DEFAULT 1
);

CREATE TABLE cart_items (
  id INT IDENTITY(1,1) PRIMARY KEY,
  user_id INT NOT NULL,
  drink_id INT NOT NULL,
  size_code CHAR(1) NOT NULL,
  sugar_level NVARCHAR(20) NOT NULL,
  ice_level NVARCHAR(20) NOT NULL,
  quantity INT NOT NULL CHECK (quantity BETWEEN 1 AND 10),  -- BR-04
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (drink_id) REFERENCES drinks(id),
  FOREIGN KEY (size_code) REFERENCES sizes(code)
);

CREATE TABLE cart_item_toppings (
  cart_item_id INT NOT NULL,
  topping_id INT NOT NULL,
  PRIMARY KEY (cart_item_id, topping_id),
  FOREIGN KEY (cart_item_id) REFERENCES cart_items(id) ON DELETE CASCADE,
  FOREIGN KEY (topping_id) REFERENCES toppings(id)
);

CREATE TABLE orders (
  id INT IDENTITY(1,1) PRIMARY KEY,
  user_id INT NOT NULL,
  order_type VARCHAR(10) NOT NULL,             -- pickup / delivery
  receiver_phone VARCHAR(10) NOT NULL,
  delivery_address NVARCHAR(255),
  shipping_fee INT NOT NULL DEFAULT 0,
  total INT NOT NULL,
  status VARCHAR(15) NOT NULL DEFAULT 'pending', -- pending, preparing, ready, completed, cancelled
  created_at DATETIME NOT NULL DEFAULT GETDATE(),
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- luu ten va gia luc dat (BR-11)
CREATE TABLE order_items (
  id INT IDENTITY(1,1) PRIMARY KEY,
  order_id INT NOT NULL,
  drink_id INT NOT NULL,
  drink_name NVARCHAR(100) NOT NULL,
  unit_price INT NOT NULL,
  size_code CHAR(1) NOT NULL,
  sugar_level NVARCHAR(20) NOT NULL,
  ice_level NVARCHAR(20) NOT NULL,
  quantity INT NOT NULL CHECK (quantity BETWEEN 1 AND 10),
  FOREIGN KEY (order_id) REFERENCES orders(id),
  FOREIGN KEY (drink_id) REFERENCES drinks(id)   -- khong cho xoa mon da co don (BR-14)
);

CREATE TABLE order_item_toppings (
  order_item_id INT NOT NULL,
  topping_id INT NOT NULL,
  topping_name NVARCHAR(50) NOT NULL,
  price INT NOT NULL,
  PRIMARY KEY (order_item_id, topping_id),
  FOREIGN KEY (order_item_id) REFERENCES order_items(id),
  FOREIGN KEY (topping_id) REFERENCES toppings(id)
);
GO
