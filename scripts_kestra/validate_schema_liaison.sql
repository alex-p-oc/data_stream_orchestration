CREATE VIEW liaison AS 
SELECT * FROM read_parquet('liaison') LIMIT 0;

WITH expected_columns AS ( 
  SELECT * FROM (VALUES
    ('product_id'),
    ('id_web')
  ) AS column_name
)

SELECT 
  CASE 
    WHEN COUNT(DISTINCT column_name) = (SELECT COUNT(*) FROM expected_columns) THEN 1
    ELSE ERROR('Invalid liaison schema')
  END
FROM information_schema.columns
WHERE table_name = 'liaison'
  AND column_name IN (SELECT column_name FROM expected_columns)