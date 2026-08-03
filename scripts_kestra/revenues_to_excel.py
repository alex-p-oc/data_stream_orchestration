import duckdb
import pandas as pd

df = duckdb.sql("""SELECT product_id, product_name, revenue, total_sales, is_premium, price FROM read_parquet('wine_report')""").df()

stats = pd.DataFrame({
  "metric": ["total_revenues", "total_sales", "total_references", "total_premium", "min_price", "max_price", "average_price", "standard_deviation_price"],
  "value": [
    df["revenue"].sum().round(2),
    df["total_sales"].sum(),
    df["product_id"].count(),
    df["is_premium"].sum(),
    df["price"].min().round(2),
    df["price"].max().round(2),
    df["price"].mean().round(2),
    df["price"].std().round(2)
  ]
})

df_sheet_data = df[['product_id', 'product_name', 'revenue']]

with pd.ExcelWriter("wine-revenues.xlsx", engine="xlsxwriter") as writer:
  df_sheet_data.to_excel(writer, sheet_name="data", index=False)
  stats.to_excel(writer, sheet_name="statistics", index=False)