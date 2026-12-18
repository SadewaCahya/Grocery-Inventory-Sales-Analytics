-- create database
CREATE DATABASE inventory_products;

-- create table 
CREATE TABLE inventory_products (
    product_id VARCHAR(50),
    product_name VARCHAR(255),
    catagory VARCHAR(100),
    supplier_id VARCHAR(50),
    supplier_name VARCHAR(255),
    stock_quantity INT,
    reorder_level INT,
    reorder_quantity INT,
    unit_price VARCHAR(50),
    date_received VARCHAR(50),
    last_order_date VARCHAR(50),
    expiration_date VARCHAR(50),
    warehouse_location VARCHAR(255),
    sales_volume INT,
    inventory_turnover_rate NUMERIC(10, 2),
    status VARCHAR(50)
);

-- import data dari .csv 

-- Hapus tanda '$' pada kolom unit_price lalu ubah tipe data unit_price menjadi NUMERIC
ALTER TABLE inventory_products
ALTER COLUMN unit_price TYPE NUMERIC(12, 2)
USING REPLACE(unit_price, '$', '')::NUMERIC(12, 2);

-- mengubah format tanggal 'MM/DD/YYYY' menjadi tipe DATE 
ALTER TABLE inventory_products
ALTER COLUMN date_received TYPE DATE USING TO_DATE(NULLIF(date_received, ''), 'MM/DD/YYYY'),
ALTER COLUMN last_order_date TYPE DATE USING TO_DATE(NULLIF(last_order_date, ''), 'MM/DD/YYYY'),
ALTER COLUMN expiration_date TYPE DATE USING TO_DATE(NULLIF(expiration_date, ''), 'MM/DD/YYYY');