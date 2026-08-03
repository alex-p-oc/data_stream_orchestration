 -- Control fields
CREATE VIEW premium AS SELECT * FROM read_csv_auto('premium-wines.csv', all_varchar=true);
SELECT
  CASE 
    WHEN COUNT(*) = 2 THEN 1
    ELSE ERROR('Invalid premium-wines.csv schema after export')
  END
FROM information_schema.columns WHERE table_name = 'premium' AND column_name IN ('product_id', 'product_name'); 

-- Control unicity
SELECT 
  CASE WHEN COUNT(*) = COUNT(DISTINCT product_id) 
    THEN 1 
    ELSE ERROR('Duplicate product_id found in premium-wines.csv file after export') 
  END 
FROM premium;

-- Control types / values
SELECT 
  CASE WHEN COUNT(*) = 0 
    THEN 1 
    ELSE ERROR('Invalid values detected in premium-wines.csv file after export') 
  END
FROM premium 
WHERE product_id IS NULL 
  OR TRIM(product_id) = ''
  OR product_name IS NULL
  OR TRIM(product_name) = ''