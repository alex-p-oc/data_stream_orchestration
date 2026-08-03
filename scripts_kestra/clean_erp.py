import duckdb
import pandas as pd

df = duckdb.sql("""SELECT product_id, price FROM read_parquet('erp')""").df()

# Verify duplicated product_id
duplicates = df[df["product_id"].duplicated(keep=False)]
if not duplicates.empty:
    print(f"Duplicates detected: {len(duplicates)}")

# clean duplicates
df = df.drop_duplicates(subset=["product_id"], keep="last")

# Convert (errors="coerce" -> convert invalid value to NaN)
df["price"] = pd.to_numeric(df["price"], errors="coerce")

# Detect invalid lines

valid_mask = (
    (df["product_id"].notna()) &
    (df["product_id"].str.strip() != "") &
    (df["price"].notna()) &
    (df["price"] >= 0)
)

# Keep track of invalid lines
df_invalid = df[~valid_mask].copy()
df_invalid["error_reason"] = ""
df_invalid.loc[df_invalid["product_id"].isna(), "error_reason"] += "invalid product_id; "
df_invalid.loc[(df_invalid["product_id"].str.strip() != ""), "error_reason"] += "empty product_id; "
df_invalid.loc[df_invalid["price"].isna(), "error_reason"] += "invalid price; "
df_invalid.loc[(df_invalid["price"] < 0), "error_reason"] += "negative price; "

# Add duplicates to error file
if not duplicates.empty:
    duplicates = duplicates.copy()
    duplicates["error_reason"] = "duplicate product_id"
    df_invalid = pd.concat([df_invalid, duplicates], ignore_index=True)

# Valid lines
df_clean = df[valid_mask]
duckdb.sql("COPY df_clean TO 'erp' (FORMAT PARQUET)")

# Export error file
if not df_invalid.empty:
    print(f"Rejected lines: {len(df_invalid)}")
    duckdb.sql("COPY df_invalid TO 'erp_rejected_rows' (FORMAT PARQUET)")
