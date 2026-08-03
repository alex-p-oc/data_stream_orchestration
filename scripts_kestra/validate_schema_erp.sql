CREATE VIEW erp AS 
SELECT * FROM read_parquet('erp') LIMIT 0;

WITH expected_columns AS ( 
  SELECT * FROM (VALUES
    ('product_id'),
    ('onsale_web'),
    ('price'),
    ('stock_quantity'),
    ('stock_status') 
  ) AS column_name
)

SELECT 
  CASE 
    WHEN COUNT(DISTINCT column_name) = (SELECT COUNT(*) FROM expected_columns) THEN 1
    ELSE ERROR('Invalid ERP schema')
  END
FROM information_schema.columns
WHERE table_name = 'erp'
  AND column_name IN (SELECT column_name FROM expected_columns)