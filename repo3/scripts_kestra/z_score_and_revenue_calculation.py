import duckdb
import pandas as pd

df = duckdb.sql("""SELECT product_id, price, sku, total_sales, product_name FROM read_parquet('erp_web')""").df()

df["revenue"] = (df["price"]*df["total_sales"]).round(2)
df["z_score"] = (df["price"] - df["price"].mean()) / df["price"].std()
df["is_premium"] = df["z_score"] > 2

duckdb.sql("COPY df TO 'wine_report' (FORMAT PARQUET)")