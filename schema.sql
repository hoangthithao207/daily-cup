-- Daily Cup - schema.sql (SQL Server) - Sprint 1 (DC-9)
-- Sprint 1 chi lam 3 bang nen: categories, drinks, users.
-- 7 bang con lai (sizes, toppings, cart_items, ...) se them o cac sprint sau.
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

CREATE TABLE categories (
  id INT IDENTITY(1,1) PRIMARY KEY,
  name NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE drinks (
  id INT IDENTITY(1,1) PRIMARY KEY,
  category_id INT NOT NULL,
  name NVARCHAR(100) NOT NULL UNIQUE,              -- BR-01
  base_price INT NOT NULL CHECK (base_price > 0),  -- BR-01
  image_url VARCHAR(255),
  status VARCHAR(15) NOT NULL DEFAULT 'available', -- available / sold_out / hidden
  FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE users (
  id INT IDENTITY(1,1) PRIMARY KEY,
  full_name NVARCHAR(100) NOT NULL,
  email NVARCHAR(100) NOT NULL UNIQUE,             -- BR-12
  password_hash NVARCHAR(255) NOT NULL,
  phone VARCHAR(10) NOT NULL,
  role VARCHAR(10) NOT NULL DEFAULT 'customer'
);
GO
