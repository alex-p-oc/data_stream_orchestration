 -- Control fields
CREATE VIEW web AS SELECT sku, total_sales, post_title FROM read_parquet('web');
SELECT
  CASE 
    WHEN COUNT(*) = 3 THEN 1
    ELSE ERROR('Invalid web schema after cleaning')
  END
FROM information_schema.columns WHERE table_name = 'web' AND column_name IN ('sku', 'total_sales', 'post_title');

-- Control unicity
SELECT 
  CASE WHEN COUNT(*) = COUNT(DISTINCT sku) 
    THEN 1 
    ELSE ERROR('Duplicate sku found in web file after cleaning') 
  END 
FROM web;

-- Control types / values
SELECT 
  CASE WHEN COUNT(*) = 0 
    THEN 1 
    ELSE ERROR('Invalid values detected in web file after cleaning') 
  END
FROM web 
WHERE 
  sku IS NULL
  OR TRIM(sku) = ''
  OR TRY_CAST(total_sales AS DOUBLE) IS NULL
  OR TRY_CAST(total_sales AS DOUBLE) < 0
  OR post_title IS NULL
  OR TRIM(post_title) = '';