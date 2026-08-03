-- Control fields
CREATE VIEW erp_web AS SELECT * FROM read_parquet('erp_web');
SELECT
  CASE 
    WHEN COUNT(*) = 5 THEN 1
    ELSE ERROR('Invalid erp_web schema after merge')
  END
FROM information_schema.columns WHERE table_name = 'erp_web' AND column_name IN ('product_id', 'price', 'sku', 'total_sales', 'product_name');

-- Control unicity
SELECT 
  CASE WHEN COUNT(*) = COUNT(DISTINCT product_id) 
    THEN 1 
    ELSE ERROR('Duplicate product_id found in erp_web file after merge') 
  END 
FROM erp_web;

-- Control types / values
SELECT 
  CASE WHEN COUNT(*) = 0 
    THEN 1 
    ELSE ERROR('Invalid values detected in erp_web file after merge') 
  END
FROM erp_web 
WHERE product_id IS NULL 
  OR TRIM(product_id) = ''
  OR TRY_CAST(price AS DOUBLE) IS NULL
  OR TRY_CAST(price AS DOUBLE) < 0
  OR sku IS NULL
  OR TRIM(sku) = ''
  OR TRY_CAST(total_sales AS DOUBLE) IS NULL
  OR TRY_CAST(total_sales AS DOUBLE) < 0
  OR product_name IS NULL
  OR TRIM(product_name) = '';