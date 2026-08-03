-- Control fields
CREATE VIEW wine_report AS SELECT * FROM read_parquet('wine_report');
SELECT
  CASE 
    WHEN COUNT(*) = 8 THEN 1
    ELSE ERROR('Invalid wine_report schema after z-score calculation')
  END
FROM information_schema.columns WHERE table_name = 'wine_report' AND column_name IN ('product_id', 'price', 'sku', 'total_sales', 'product_name', 'revenue', 'z_score', 'is_premium');

-- Control unicity
SELECT 
  CASE WHEN COUNT(*) = COUNT(DISTINCT product_id) 
    THEN 1 
    ELSE ERROR('Duplicate product_id found in wine_report file after z-score calculation') 
  END 
FROM wine_report;

-- Control types / values / revenues / premium wine
SELECT 
  CASE WHEN COUNT(*) = 0 
    THEN 1 
    ELSE ERROR('Invalid values detected in wine_report file after z-score calculation') 
  END
FROM wine_report 
WHERE product_id IS NULL 
  OR TRIM(product_id) = ''
  OR TRY_CAST(price AS DOUBLE) IS NULL
  OR TRY_CAST(price AS DOUBLE) < 0
  OR sku IS NULL
  OR TRIM(sku) = ''
  OR TRY_CAST(total_sales AS DOUBLE) IS NULL
  OR TRY_CAST(total_sales AS DOUBLE) < 0
  OR product_name IS NULL
  OR TRIM(product_name) = ''
  OR TRY_CAST(revenue AS DOUBLE) IS NULL
  OR TRY_CAST(z_score AS DOUBLE) IS NULL
  OR TRY_CAST(is_premium AS BOOLEAN) IS NULL
  OR revenue <> ROUND(price*total_sales, 2)
  OR (is_premium <> (z_score > 2));

-- Control z-scores
WITH stats AS (
  SELECT AVG(price) AS avg_price, STDDEV(price) AS std_price FROM wine_report
), computed AS 
( 
  SELECT a.*, (a.price - b.avg_price) / NULLIF(b.std_price, 0) AS expected_z_score
  FROM wine_report a CROSS JOIN stats b
)     
SELECT 
  CASE WHEN COUNT(*) = 0 
    THEN 1 
    ELSE ERROR('Invalid z-score detected in wine_report file after z-score calculation') 
  END
FROM computed 
WHERE ROUND(z_score,6) <> ROUND(expected_z_score, 6);