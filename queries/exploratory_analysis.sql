-- 1. distribusi kategori produk untuk melihat kategori yang mendominasi

SELECT
	inventory_products,
	COUNT(product_id) AS total_product
FROM inventory_products
GROUP BY inventory_products
ORDER BY total_product DESC;	

-- 2. cek status produk untuk mengetahui distribusi status dan proporsi keseluruhan datanya

SELECT
    status,
    COUNT(*) AS total_products,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM inventory_products
GROUP BY status
ORDER BY total_products DESC;

-- 3. memerika potensi masalah stok

SELECT
    product_id,
    product_name,
    stock_quantity,
    reorder_level,
    CASE
        WHEN stock_quantity = 0 THEN 'Out of Stock'
        WHEN stock_quantity < reorder_level THEN 'Low Stock'
        WHEN stock_quantity = reorder_level THEN 'Reorder Threshold'
        ELSE 'Sufficient Stock'
    END AS stock_condition
FROM inventory_products
ORDER BY stock_quantity ASC;

-- 4. mengidentifikasi produk yang mendekati kadaluwarsa

SELECT
    product_id,
    product_name,
    expiration_date,
    date_received,
    expiration_date - date_received AS shelf_life_days
FROM inventory_products
ORDER BY shelf_life_days ASC;

-- 5. mengidentifikasi produk dengna perputaran inventory tertinggi

SELECT
    product_id,
    product_name,
    sales_volume,
    stock_quantity,
    inventory_turnover_rate
FROM inventory_products
ORDER BY inventory_turnover_rate DESC
LIMIT 20;