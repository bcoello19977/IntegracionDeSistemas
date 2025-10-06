
-- Integración de Sistemas - Schema base (SQL Server T-SQL)

IF DB_ID('IntegracionSistemasDW') IS NULL
    CREATE DATABASE IntegracionSistemasDW;
GO
USE IntegracionSistemasDW;
GO

-- STAGING
IF OBJECT_ID('stg_products') IS NOT NULL DROP TABLE stg_products;
CREATE TABLE stg_products(
  product_id INT,
  name NVARCHAR(120),
  category NVARCHAR(60),
  unit_price DECIMAL(12,2)
);

IF OBJECT_ID('stg_customers') IS NOT NULL DROP TABLE stg_customers;
CREATE TABLE stg_customers(
  customer_id INT,
  name NVARCHAR(120),
  city NVARCHAR(60),
  segment NVARCHAR(50)
);

IF OBJECT_ID('stg_orders') IS NOT NULL DROP TABLE stg_orders;
CREATE TABLE stg_orders(
  order_id INT,
  order_date DATE,
  customer_id INT,
  product_id INT,
  quantity INT,
  unit_price DECIMAL(12,2),
  discount DECIMAL(5,2),
  order_month CHAR(7) NULL, -- YYYY-MM
  line_total DECIMAL(14,2) NULL
);

IF OBJECT_ID('stg_api_orders') IS NOT NULL DROP TABLE stg_api_orders;
CREATE TABLE stg_api_orders(
  api_order_id NVARCHAR(30),
  user_external_id NVARCHAR(30),
  status NVARCHAR(20),
  items_count INT,
  items_total DECIMAL(14,2),
  created_at DATETIME2 NULL
);

IF OBJECT_ID('stg_row_errors') IS NOT NULL DROP TABLE stg_row_errors;
CREATE TABLE stg_row_errors(
  source_table NVARCHAR(50),
  raw_payload NVARCHAR(MAX),
  error_reason NVARCHAR(200),
  error_ts DATETIME2 DEFAULT(SYSDATETIME())
);

-- DIMENSIONS
IF OBJECT_ID('dw_dim_product') IS NOT NULL DROP TABLE dw_dim_product;
CREATE TABLE dw_dim_product(
  product_key INT IDENTITY(1,1) PRIMARY KEY,
  product_id INT UNIQUE,
  name NVARCHAR(120),
  category NVARCHAR(60)
);

IF OBJECT_ID('dw_dim_customer') IS NOT NULL DROP TABLE dw_dim_customer;
CREATE TABLE dw_dim_customer(
  customer_key INT IDENTITY(1,1) PRIMARY KEY,
  customer_id INT UNIQUE,
  name NVARCHAR(120),
  city NVARCHAR(60),
  segment NVARCHAR(50)
);

-- FACTS
IF OBJECT_ID('dw_fact_sales') IS NOT NULL DROP TABLE dw_fact_sales;
CREATE TABLE dw_fact_sales(
  sales_key INT IDENTITY(1,1) PRIMARY KEY,
  order_id INT,
  order_date DATE,
  customer_key INT,
  product_key INT,
  quantity INT,
  unit_price DECIMAL(12,2),
  discount DECIMAL(5,2),
  line_total DECIMAL(14,2),
  order_month CHAR(7)
);

IF OBJECT_ID('dw_fact_api_orders') IS NOT NULL DROP TABLE dw_fact_api_orders;
CREATE TABLE dw_fact_api_orders(
  api_sales_key INT IDENTITY(1,1) PRIMARY KEY,
  api_order_id NVARCHAR(30),
  customer_key INT NULL,
  is_known_user BIT,
  status NVARCHAR(20),
  items_count INT,
  items_total DECIMAL(14,2),
  created_at DATETIME2
);

-- INDEXES
CREATE INDEX IX_stg_orders_month ON stg_orders(order_month);
CREATE INDEX IX_fact_sales_month ON dw_fact_sales(order_month);
