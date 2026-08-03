import duckdb
import pandas as pd

df = duckdb.sql("""SELECT product_id, id_web FROM read_parquet('liaison')""").df()

# Remove empty lines
df = df.dropna(how="all")

# Convert (errors="coerce" -> convert invalid value to NaN)
df["product_id"] = pd.to_numeric(df["product_id"], errors="coerce")

# Detect invalid lines
valid_mask = (
    (df["product_id"].notna()) &
    (df["id_web"].notna()) &
    (df["id_web"].str.strip() != "")
)

# Keep track of invalid lines
df_invalid = df[~valid_mask].copy()
df_invalid["error_reason"] = ""
df_invalid.loc[df_invalid["product_id"].isna(), "error_reason"] += "invalid product_id; "
df_invalid.loc[(df_invalid["id_web"].isna()), "error_reason"] += "invalid id_web; "
df_invalid.loc[(df_invalid["id_web"].str.strip() == ""), "error_reason"] += "empty id_web; "

df_valid = df[valid_mask]

# Verify duplicated product_id
duplicates = df_valid[df_valid["product_id"].duplicated(keep=False)]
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
    duckdb.sql("COPY df_invalid TO 'liaison_rejected_rows' (FORMAT PARQUET)")

# Clean duplicates
df_clean = df_valid.drop_duplicates(subset=["product_id"], keep="last")

duckdb.sql("COPY df_clean TO 'liaison' (FORMAT PARQUET)")

