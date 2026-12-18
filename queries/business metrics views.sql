

-- 1. VIEW UTAMA (FACT TABLE): vw_inventory_master
-- Menyediakan metrik valuasi stok, estimasi omzet, status kesehatan stok,
-- serta klasifikasi risiko kedaluwarsa per item produk.
CREATE OR REPLACE VIEW vw_inventory_master AS
WITH ref_date AS (
    SELECT GREATEST(MAX(date_received), MAX(last_order_date)) AS snapshot_date
    FROM inventory_products
)
SELECT 
    p.product_id,
    p.product_name,
    p.catagory AS category,
    p.supplier_id,
    p.supplier_name,
    p.warehouse_location,
    p.status,
    p.stock_quantity,
    p.reorder_level,
    p.reorder_quantity,
    p.unit_price,
    p.sales_volume,
    p.inventory_turnover_rate,
    p.date_received,
    p.last_order_date,
    p.expiration_date,

    -- Metrik Valuasi Finansial
    ROUND((p.stock_quantity * p.unit_price), 2) AS inventory_value,
    ROUND((p.sales_volume * p.unit_price), 2) AS estimated_revenue,

    -- Metrik Umur Simpan & Sisa Hari Kedaluwarsa
    (p.expiration_date - p.date_received) AS shelf_life_days,
    (p.expiration_date - r.snapshot_date) AS days_until_expired,

    -- Segmentasi Kesehatan Stok
    CASE 
        WHEN p.stock_quantity = 0 THEN 'Out of Stock'
        WHEN p.stock_quantity <= p.reorder_level THEN 'Below Reorder Level'
        ELSE 'Healthy Stock'
    END AS stock_health_status,

    -- Segmentasi Risiko Kedaluwarsa
    CASE 
        WHEN p.expiration_date < r.snapshot_date THEN 'Expired'
        WHEN p.expiration_date <= r.snapshot_date + INTERVAL '30 days' THEN 'Expiring Soon (<30 Days)'
        ELSE 'Safe'
    END AS expiry_risk_status
FROM inventory_products p
CROSS JOIN ref_date r
WHERE p.expiration_date >= p.date_received;


-- 2. VIEW PERFORMA KATEGORI: vw_category_performance
-- Agregasi kinerja finansial, perputaran barang, dan potensi dead stock per kategori.
CREATE OR REPLACE VIEW vw_category_performance AS
SELECT 
    category,
    COUNT(DISTINCT product_id) AS total_skus,
    SUM(stock_quantity) AS total_stock_units,
    ROUND(SUM(inventory_value), 2) AS total_inventory_value,
    SUM(sales_volume) AS total_units_sold,
    ROUND(SUM(estimated_revenue), 2) AS total_estimated_revenue,
    ROUND(AVG(inventory_turnover_rate), 2) AS avg_turnover_rate,
    ROUND(
        SUM(CASE WHEN status = 'Discontinued' THEN inventory_value ELSE 0 END), 
        2
    ) AS discontinued_dead_stock_value
FROM vw_inventory_master
GROUP BY category
ORDER BY total_estimated_revenue DESC;


-- 3. VIEW EVALUASI PEMASOK: vw_supplier_scorecard
-- Mengukur kontribusi penjualan, kecepatan perputaran stok, dan item kritis per supplier.
CREATE OR REPLACE VIEW vw_supplier_scorecard AS
SELECT 
    supplier_id,
    supplier_name,
    COUNT(DISTINCT product_id) AS total_products_supplied,
    SUM(stock_quantity) AS total_stock_on_hand,
    SUM(sales_volume) AS total_sales_volume,
    ROUND(SUM(estimated_revenue), 2) AS total_revenue_contribution,
    ROUND(AVG(inventory_turnover_rate), 2) AS avg_turnover_rate,
    COUNT(
        CASE WHEN stock_health_status IN ('Out of Stock', 'Below Reorder Level') THEN 1 END
    ) AS critical_stock_items
FROM vw_inventory_master
GROUP BY supplier_id, supplier_name
ORDER BY total_revenue_contribution DESC;


-- 4. VIEW PRIORITAS TINDAKAN GUDANG: vw_actionable_alerts
-- Menyaring produk berisiko tinggi yang membutuhkan tindakan segera (restock, diskon cepat, atau clearance).
CREATE OR REPLACE VIEW vw_actionable_alerts AS
SELECT 
    product_id,
    product_name,
    category,
    supplier_name,
    warehouse_location,
    status,
    stock_quantity,
    reorder_level,
    reorder_quantity,
    unit_price,
    inventory_value AS at_risk_value,
    days_until_expired,
    stock_health_status,
    expiry_risk_status,
    CASE 
        WHEN expiry_risk_status = 'Expired' THEN 'Immediate Disposal / Write-off'
        WHEN expiry_risk_status = 'Expiring Soon (<30 Days)' AND stock_quantity > 0 THEN 'Flash Sale / Clearance Discount'
        WHEN status = 'Discontinued' AND stock_quantity > 0 THEN 'Liquidate Dead Stock'
        WHEN stock_health_status = 'Out of Stock' THEN 'Urgent Restock Required'
        WHEN stock_health_status = 'Below Reorder Level' THEN 'Schedule Reorder'
        ELSE 'Monitor'
    END AS recommended_action
FROM vw_inventory_master
WHERE 
    expiry_risk_status IN ('Expired', 'Expiring Soon (<30 Days)')
    OR stock_health_status IN ('Out of Stock', 'Below Reorder Level')
    OR (status = 'Discontinued' AND stock_quantity > 0)
ORDER BY at_risk_value DESC;