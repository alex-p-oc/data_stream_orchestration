 -- Control fields (data sheet)
CREATE VIEW data AS SELECT * FROM read_xlsx('wine-revenues.xlsx', sheet='data');
SELECT
  CASE 
    WHEN COUNT(*) = 3 THEN 1
    ELSE ERROR('Invalid wine-revenues.xlsx/data schema after export')
  END
FROM information_schema.columns WHERE table_name = 'data' AND column_name IN ('product_id', 'product_name', 'revenue'); 

-- Control unicity (data sheet)
SELECT 
  CASE WHEN COUNT(*) = COUNT(DISTINCT product_id) 
    THEN 1 
    ELSE ERROR('Duplicate product_id found in wine-revenues.xlsx/data file after export') 
  END 
FROM data;

-- Control types / values (data sheet)
SELECT 
  CASE WHEN COUNT(*) = 0 
    THEN 1 
    ELSE ERROR('Invalid values detected in wine-revenues.xlsx/data file after export') 
  END
FROM data 
WHERE product_id IS NULL 
  OR TRIM(product_id) = ''
  OR product_name IS NULL
  OR TRIM(product_name) = ''
  OR TRY_CAST(revenue AS DOUBLE) IS NULL;

 -- Control fields (statistics sheet)
CREATE VIEW stats AS SELECT * FROM read_xlsx('wine-revenues.xlsx', sheet='statistics');
SELECT
  CASE 
    WHEN COUNT(*) = 2 THEN 1
    ELSE ERROR('Invalid wine-revenues.xlsx/statistics schema after export')
  END
FROM information_schema.columns WHERE table_name = 'stats' AND column_name IN ('metric', 'value');

-- Control types / values (statistics sheet)
SELECT 
  CASE WHEN COUNT(*) = 0 
    THEN 1 
    ELSE ERROR('Invalid values detected in wine-revenues.xlsx/statistics file after export') 
  END
FROM stats 
WHERE metric IS NULL 
  OR TRIM(metric) = ''
  OR TRY_CAST("value" AS DOUBLE) IS NULL
  OR TRY_CAST("value" AS DOUBLE) < 0;