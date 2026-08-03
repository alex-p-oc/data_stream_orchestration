CREATE VIEW web AS 
SELECT * FROM read_parquet('web') LIMIT 0;

WITH expected_columns AS ( 
  SELECT * FROM (VALUES
    ('sku'),
    ('virtual'),
    ('downloadable'),
    ('rating_count'),
    ('average_rating'),
    ('total_sales'),
    ('tax_status'),
    ('tax_class'),
    ('post_author'),
    ('post_date'),
    ('post_date_gmt'),
    ('post_content'),
    ('post_title'),
    ('post_excerpt'),
    ('post_status'),
    ('comment_status'),
    ('ping_status'),
    ('post_password'),
    ('post_name'),
    ('post_modified'),
    ('post_modified_gmt'),
    ('post_content_filtered'),
    ('post_parent'),
    ('guid'),
    ('menu_order'),
    ('post_type'),
    ('post_mime_type'),
    ('comment_count')
  ) AS column_name
)

SELECT 
  CASE 
    WHEN COUNT(DISTINCT column_name) = (SELECT COUNT(*) FROM expected_columns) THEN 1
    ELSE ERROR('Invalid Web schema')
  END
FROM information_schema.columns
WHERE table_name = 'web'
  AND column_name IN (SELECT column_name FROM expected_columns)
