 -- Control fields
CREATE VIEW liaison AS SELECT * FROM read_parquet('liaison');
SELECT
  CASE 
    WHEN COUNT(*) = 2 THEN 1
    ELSE ERROR('Invalid liaison schema after cleaning')
  END
FROM information_schema.columns WHERE table_name = 'liaison' AND column_name IN ('product_id', 'id_web');

-- Control unicity
SELECT 
  CASE WHEN COUNT(*) = COUNT(DISTINCT product_id) 
    THEN 1 
    ELSE ERROR('Duplicate product_id found in liaison file after cleaning') 
  END 
FROM liaison;

-- Control types / values
SELECT 
  CASE WHEN COUNT(*) = 0 
    THEN 1 
    ELSE ERROR('Invalid values detected in liaison file after cleaning') 
  END
FROM liaison 
WHERE product_id IS NULL OR id_web IS NULL;