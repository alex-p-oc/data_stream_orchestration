import duckdb
import pandas as pd

# Get only products
df = duckdb.sql("""SELECT sku, total_sales, post_title FROM read_parquet('web') WHERE post_type == 'product'""").df()

# Remove empty lines
df = df.dropna(how="all")

# Convert (errors="coerce" -> convert invalid value to NaN)
df["total_sales"] = pd.to_numeric(df["total_sales"], errors="coerce")

# Detect invalid lines
valid_mask = (
    (df["sku"].notna()) &
    (df["sku"].str.strip() != "") &
    (df["total_sales"].notna()) &
    (df["total_sales"] >= 0) &
    (df["post_title"].notna()) &
    (df["post_title"].str.strip() != "")
)

# Keep track of invalid lines
df_invalid = df[~valid_mask].copy()
df_invalid["error_reason"] = ""
df_invalid.loc[df_invalid["sku"].isna(), "error_reason"] += "invalid sku; "
df_invalid.loc[(df_invalid["sku"].str.strip() == ""), "error_reason"] += "empty sku; "
df_invalid.loc[df_invalid["total_sales"].isna(), "error_reason"] += "invalid total_sales; "
df_invalid.loc[df_invalid["total_sales"] < 0, "error_reason"] += "negative total_sales; "
df_invalid.loc[df_invalid["post_title"].isna(), "error_reason"] += "invalid post_title; "
df_invalid.loc[(df_invalid["post_title"].str.strip() == ""), "error_reason"] += "empty post_title; "

df_valid = df[valid_mask]

# Verify duplicated product_id
duplicates = df_valid[df_valid["sku"].duplicated(keep=False)]
if not duplicates.empty:
    print(f"Duplicates detected: {len(duplicates)}")

# Add duplicates to error file
if not duplicates.empty:
    duplicates = duplicates.copy()
    duplicates["error_reason"] = "duplicate product_id"
    df_invalid = pd.concat([df_invalid, duplicates], ignore_index=True)

# Export error file
if not df_invalid.empty:
    print(f"Rejected lines: {len(df_invalid)}")
    duckdb.sql("COPY df_invalid TO 'web_rejected_rows' (FORMAT PARQUET)")

# Clean duplicates
df_clean = df_valid.drop_duplicates(subset=["sku"], keep="last")

# Export clean file
duckdb.sql("COPY df_clean TO 'web' (FORMAT PARQUET)")
