-- Drop the table if it exists to ensure a fresh setup
DROP TABLE IF EXISTS supplier_retailer;

-- Create the table structure for the supplier and retailer sales data
CREATE TABLE supplier_retailer (
    year INT,
    month INT,
    supplier VARCHAR(100),
    item_code TEXT,
    item_description VARCHAR(100),
    item_type VARCHAR(50),
    retail_sales NUMERIC(10, 2),
    retail_transfer INT,
    warehouse_sales INT
);