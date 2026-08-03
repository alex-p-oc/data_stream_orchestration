-- Control fields
CREATE VIEW erp AS SELECT * FROM read_parquet('erp');
SELECT 
  CASE WHEN COUNT(*) = 2 THEN 1 
  ELSE ERROR('Invalid ERP schema after cleaning') END
FROM information_schema.columns WHERE table_name = 'erp' AND column_name IN ('product_id', 'price');

-- Control unicity
SELECT 
  CASE WHEN COUNT(*) = COUNT(DISTINCT product_id) THEN 1 
  ELSE ERROR('Duplicate product_id found in erp file after cleaning') END 
FROM erp;

-- Control types / values
SELECT 
  CASE WHEN COUNT(*) = 0 THEN 1 
  ELSE ERROR('Invalid values detected in erp file after cleaning') END
FROM erp 
WHERE 
  product_id IS NULL
  OR TRIM(product_id) = ''
  OR TRY_CAST(price AS DOUBLE) IS NULL
  OR TRY_CAST(price AS DOUBLE) < 0;