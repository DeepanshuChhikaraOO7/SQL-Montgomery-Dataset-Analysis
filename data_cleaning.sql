-- This script contains all the data cleaning and preparation steps for the supplier_retailer table.

-- Step 1: Delete rows with non-standard item codes ('BC', 'WC') that do not match the expected format.
DELETE FROM supplier_retailer
WHERE item_code IN ('BC', 'WC');

-- Step 2: Clean the item_code column by removing the character 'A' from values to standardize the format.
UPDATE supplier_retailer
SET item_code = REPLACE(item_code, 'A', '')
WHERE item_code LIKE '%A%';

-- Step 3: Change the data type of the item_code column from TEXT to INTEGER for proper numerical analysis.
ALTER TABLE supplier_retailer
ALTER COLUMN item_code TYPE INT USING item_code::INTEGER;

-- Step 4: Perform a comprehensive check for NULL values across all columns to verify data integrity.
-- A count of 0 for each column indicates that no data is missing.
SELECT
    COUNT(*) FILTER (WHERE "year" IS NULL) AS year_null,
    COUNT(*) FILTER (WHERE "month" IS NULL) AS month_null,
    COUNT(*) FILTER (WHERE supplier IS NULL) AS supplier_null,
    COUNT(*) FILTER (WHERE item_code IS NULL) AS ic_null,
    COUNT(*) FILTER (WHERE item_description IS NULL) AS id_null,
    COUNT(*) FILTER (WHERE item_type IS NULL) AS it_null,
    COUNT(*) FILTER (WHERE retail_sales IS NULL) AS rs_null,
    COUNT(*) FILTER (WHERE retail_transfer IS NULL) AS rt_null,
    COUNT(*) FILTER (WHERE warehouse_sales IS NULL) AS ws_null
FROM
    supplier_retailer;

-- Conclusion: After cleaning, the data integrity check confirms that there are 0 null values in every column.
-- The dataset is now clean, standardized, and ready for analysis.