/*
Business Question 1: Which Suppliers or Item Types perform better in Retail vs Warehouse channels?
*/

-- By Suppliers - Retail Sales
SELECT
    supplier,
    SUM(retail_sales) AS sum_of_retailer_sales
FROM
    supplier_retailer
WHERE
    supplier NOT IN ('', 'Default')
GROUP BY
    supplier
ORDER BY
    sum_of_retailer_sales DESC
LIMIT 3;

-- By Suppliers - Warehouse Sales
SELECT
    supplier,
    SUM(warehouse_sales) AS sum_of_warehouse_sales
FROM
    supplier_retailer
WHERE
    supplier NOT IN ('', 'Default')
GROUP BY
    supplier
ORDER BY
    sum_of_warehouse_sales DESC
LIMIT 10; -- Showing top 10 to see where the top 3 retail suppliers land

-- By Item Types - Retail Sales
SELECT
    item_type,
    SUM(retail_sales) AS sum_of_retailer_sales
FROM
    supplier_retailer
WHERE
    item_type NOT IN ('', 'REF', 'NON-ALCOHOL', 'STR_SUPPLIES', 'DUNNAGE')
GROUP BY
    item_type
ORDER BY
    sum_of_retailer_sales DESC;

-- By Item Types - Warehouse Sales
SELECT
    item_type,
    SUM(warehouse_sales) AS sum_of_warehouse_sales
FROM
    supplier_retailer
WHERE
    item_type NOT IN ('', 'REF', 'NON-ALCOHOL', 'STR_SUPPLIES', 'DUNNAGE')
GROUP BY
    item_type
ORDER BY
    sum_of_warehouse_sales DESC;
-- Conclusion: The analysis reveals that a channel-specific strategy is essential for maximizing sales.
--
-- Supplier Performance:
-- Top retail suppliers are also critical to the warehouse channel, though their performance ranking shifts.
--   - E & J GALLO WINERY: Shows an 18% sales increase from Retail (1st) to Warehouse (5th).
--   - DIAGEO NORTH AMERICA INC: Shows a 17% sales increase from Retail (2nd) to Warehouse (7th).
--   - CONSTELLATION BRANDS: Shows a 9.5% sales decrease, indicating a stronger retail focus.
--
-- Item Type Performance:
-- The data shows extreme performance differences by channel, confirming that customers purchase different product types through distinct channels.
--   - LIQUOR: Sales collapse by 88% in the Warehouse, establishing it as a fundamentally direct-to-consumer (Retail) product.
--   - WINE: Sees a strong 54% sales increase in the Warehouse, making it a versatile product that excels in B2B.
--   - BEER: Exhibits a massive 1,036% sales increase, proving it is overwhelmingly a Warehouse-driven, B2B product.
--   - KEGS: Sells exclusively in the Warehouse channel.
--
-- Final Recommendation: The business must adopt a product-specific channel strategy. Prioritize B2B distributors (Warehouse) for BEER and KEGS, prioritize direct customers (Retail) for LIQUOR, and implement a hybrid strategy for WINE to maximize its strong performance in both channels.


/*
Business Question 2: Which months see the highest demand, and is it consistent across Suppliers or Item Types? Should the warehouse stockpile before peak months?
*/
-- Overall Monthly Demand
SELECT
    month,
    SUM(retail_sales + warehouse_sales) AS total_demand
FROM
    supplier_retailer
GROUP BY
    month
ORDER BY
    total_demand DESC;

-- Monthly Demand by Item Type
SELECT
    item_type,
    month,
    SUM(retail_sales + warehouse_sales) AS total_demand
FROM
    supplier_retailer
WHERE
    item_type IN ('BEER', 'WINE', 'LIQUOR')
GROUP BY
    item_type,
    month
ORDER BY
    item_type ASC,
    total_demand DESC;

-- Monthly Demand by Top Suppliers
SELECT
    supplier,
    month,
    SUM(retail_sales + warehouse_sales) AS total_demand
FROM
    supplier_retailer
WHERE
    supplier IN ('CROWN IMPORTS', 'MILLER BREWING COMPANY', 'ANHEUSER BUSCH INC')
GROUP BY
    supplier,
    month
ORDER BY
    supplier ASC,
    total_demand DESC;
-- Conclusion: The analysis confirms that the business experiences a powerful and consistent demand peak in July. This summer spike is not an average of conflicting trends but a uniform pattern across the entire business portfolio. The July peak is reflected consistently across all major item types (Beer, Wine, Liquor) and is perfectly aligned with the sales patterns of our top suppliers (Crown Imports, Miller Brewing Company, Anheuser Busch Inc.), who all record their highest sales in July. This indicates that overall business performance is heavily driven by a single, predictable peak season.
--
-- Recommendation on Stockpiling: Yes, absolutely. The warehouse must implement a focused stockpiling strategy centered on the summer. Inventory for all major product lines, especially beer from key partners, should be significantly increased starting in late spring (May/June) to prevent stockouts and maximize revenue during this critical peak period.


/*
Business Question 3: Are we over-reliant on a few suppliers? What happens if a top supplier fails to deliver?
*/
WITH total_demand_per_supplier AS (
    SELECT
        supplier,
        SUM(retail_sales + warehouse_sales) AS total_demand
    FROM
        supplier_retailer
    WHERE
        supplier NOT IN ('', 'Default')
    GROUP BY
        supplier
)
SELECT
    supplier,
    total_demand,
    ROUND((total_demand / (SELECT SUM(total_demand) FROM total_demand_per_supplier)) * 100, 2) AS percentage_of_total
FROM
    total_demand_per_supplier
ORDER BY
    total_demand DESC
LIMIT 3;
-- Conclusion: Yes, the business is significantly over-reliant on its top three suppliers: Crown Imports, Miller Brewing Company, and Anheuser Busch Inc. Together, these three partners account for 47.11% of the company's total sales volume, representing a high concentration of risk. A failure to deliver from just one of these suppliers, particularly in the months leading up to the July peak, would be catastrophic, leading to a massive, unrecoverable loss of revenue. This risk requires immediate strategic action, including diversifying the supplier base for the beer category and negotiating stronger Service Level Agreements (SLAs) with top partners to guarantee supply during the peak season.


/*
Business Question 4: Which items are being moved around internally more than actually sold? Is this inefficiency or a stocking strategy?
*/
-- Internal Transfers by Item Type
SELECT
    item_type,
    SUM(retail_transfer) AS sum_of_retail_transfer
FROM
    supplier_retailer
WHERE
    item_type IN ('BEER', 'WINE', 'LIQUOR')
GROUP BY
    item_type;

-- Retail Sales by Item Type
SELECT
    item_type,
    SUM(retail_sales) AS sum_of_retail_sales
FROM
    supplier_retailer
WHERE
    item_type IN ('BEER', 'WINE', 'LIQUOR')
GROUP BY
    item_type;
-- Conclusion: The analysis reveals a very high rate of internal transfers relative to sales, with transfer-to-sales ratios near 1.0 for all major categories. This pattern is indicative of an active and necessary stocking strategy, not inefficiency. It suggests the business operates on a "just-in-time" or highly responsive inventory model, constantly moving products to retail outlets with the highest demand to prevent stockouts and maximize sales. The only potential inefficiency was noted in non-core items, which require separate investigation.


/*
Business Question 5: Are Warehouse sales competing against retail outlets? Should some products be restricted to only one channel?
*/
-- Conclusion: No, the data strongly suggests the channels are complementary, serving fundamentally different markets. LIQUOR is clearly a direct-to-consumer Retail product, while BEER is overwhelmingly a B2B Warehouse product. WINE is the only category that performs strongly in both.
--
-- Recommendation on Channel Exclusivity: Yes, the data supports creating channel-exclusive strategies.
--   - Restrict LIQUOR to the Retail Channel to simplify inventory and B2B sales focus.
--   - Prioritize BEER for the Warehouse Channel, treating it primarily as a B2B product.
--   - Do NOT restrict WINE, as it is a star performer in both channels and must remain a core offering for both direct and B2B customers.


/*
Business Question 6: Which items sell well but don’t justify stocking space? Suggest SKU rationalization.
*/
WITH sku_performance AS (
    SELECT
        item_description,
        SUM(retail_sales) AS total_sales,
        SUM(retail_transfer) AS total_transfers
    FROM
        supplier_retailer
    GROUP BY
        item_description
)
SELECT
    item_description,
    total_sales,
    total_transfers,
    CASE
        WHEN total_sales = 0 THEN 999 -- Assign a high ratio for items that are only transferred
        ELSE ROUND(total_transfers / total_sales, 2)
    END AS transfer_to_sales_ratio
FROM
    sku_performance
WHERE
    total_sales > 1000
ORDER BY
    transfer_to_sales_ratio DESC
LIMIT 20;
-- Conclusion: The "White Claw Variety Pack" is a prime example of an inefficient SKU. With a transfer-to-sales ratio of 1.12, we are performing 112 internal transfers for every 100 units sold, representing a significant hidden logistical cost. Items with similarly high ratios are top candidates for SKU rationalization.
--
-- Recommendation: For each high-ratio SKU, we should INVESTIGATE the reason for high transfers, CONSOLIDATE the item to be a store-exclusive in top-performing locations, or DE-LIST it entirely to free up resources for more efficient products.


/*
Business Question 7: Identify Top 10 High-Risk SKUs — items with high Retail Transfers but low actual sales.
*/
-- This query identifies SKUs with high logistical movement relative to their sales, flagging them as "high-risk" for inefficiency.
WITH sku_performance AS (
    SELECT
        item_description,
        SUM(retail_sales) AS total_sales,
        SUM(retail_transfer) AS total_transfers
    FROM
        supplier_retailer
    GROUP BY
        item_description
)
SELECT
    item_description,
    total_sales,
    total_transfers,
    CASE
        WHEN total_sales = 0 AND total_transfers > 0 THEN 999
        WHEN total_sales = 0 THEN 0
        ELSE ROUND(total_transfers / total_sales, 2)
    END AS transfer_to_sales_ratio
FROM
    sku_performance
WHERE
    total_sales > 1000 -- Focus on items with meaningful sales volume
ORDER BY
    transfer_to_sales_ratio DESC
LIMIT 10;
-- Conclusion: The SKUs identified by this query represent a logistical risk. Their high transfer-to-sales ratios indicate that significant effort is spent moving these items internally compared to the revenue they generate, making them prime candidates for the rationalization process mentioned previously.


/*
Business Question 8: Should Bulk Inventory be held at the Retail or Warehouse Level?
*/
SELECT
    item_type,
    SUM(retail_sales) AS total_retail_sales,
    SUM(retail_transfer) AS total_internal_transfers,
    ROUND(SUM(retail_transfer) / SUM(retail_sales), 2) AS transfer_to_sales_ratio
FROM
    supplier_retailer
WHERE
    item_type IN ('BEER', 'WINE', 'LIQUOR')
GROUP BY
    item_type
ORDER BY
    transfer_to_sales_ratio DESC;
-- Conclusion: The data proves that the business is designed for bulk inventory to be held at the **Warehouse**. The consistently high transfer-to-sales ratios across all major categories show that retail outlets are fulfillment centers, not storage facilities. Forcing retail stores to hold bulk inventory would be fundamentally inefficient and counterproductive to the established operational model.


/*
Business Question 9: Predict Next Quarter’s Demand.
*/
SELECT
    year,
    month,
    SUM(retail_sales + warehouse_sales) AS total_sales
FROM
    supplier_retailer
GROUP BY
    "year",
    month
ORDER BY
    year,
    month;
-- Conclusion: This line of analysis must be halted. The key finding to report to stakeholders is not a forecast, but a **critical warning about the quality of the data itself**. The dataset is incomplete, with missing months and years, making any prediction or long-term trend analysis pure speculation. The top-priority recommendation is to **fix the data collection process**. Without a complete and contiguous record of sales, the business cannot reliably answer fundamental questions about its own performance, growth, or seasonality.


/*
Business Question 10: Find Supplier Power Index — Which supplier has the most consistent demand across channels?
*/
WITH retail_ranks AS (
    SELECT
        supplier,
        RANK() OVER (ORDER BY SUM(retail_sales) DESC) AS supplier_retail_rank
    FROM
        supplier_retailer
    WHERE
        supplier NOT IN ('', 'Default')
    GROUP BY
        supplier
),
warehouse_ranks AS (
    SELECT
        supplier,
        RANK() OVER (ORDER BY SUM(warehouse_sales) DESC) AS supplier_warehouse_rank
    FROM
        supplier_retailer
    WHERE
        supplier NOT IN ('', 'Default')
    GROUP BY
        supplier
)
SELECT
    rr.supplier,
    (rr.supplier_retail_rank + wr.supplier_warehouse_rank) AS power_index_score
FROM
    retail_ranks AS rr
JOIN
    warehouse_ranks AS wr ON rr.supplier = wr.supplier
ORDER BY
    power_index_score
LIMIT 10;
-- Conclusion: Based on the Supplier Power Index, which measures combined rank across both channels, **E & J Gallo Winery (Score: 6)** is our most powerful and consistent supplier, demonstrating top-tier performance in both retail and warehouse. They are followed by other critical partners like Anheuser Busch Inc. (7), Miller Brewing Company (8), Crown Imports (8), and Diageo (9). These suppliers are the most reliable drivers of revenue and should be considered our most strategic partners.