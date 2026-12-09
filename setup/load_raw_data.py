"""
Load the 10 yearly book CSVs into RAW.BOOKS in Snowflake.

Self-contained. Uses the same key pair as dbt, so no password is needed.
Prerequisites: Step 2 done, and the stage, file format and 10 tables from
02_load_raw_data.sql already created (they are: your SELECT returned 0 rows, not an error).

Usage:
    python3 load_raw_data.py "/Users/ninadmale/Desktop/Projects/Snowflake/books_dbt"
"""

import glob
import os
import sys

import snowflake.connector

# Read from environment variables so no account details live in the code:
#   export SNOWFLAKE_ACCOUNT="ORGNAME-ACCOUNTNAME"
#   export SNOWFLAKE_USER="YOUR_SNOWFLAKE_USERNAME"
ACCOUNT = os.environ.get("SNOWFLAKE_ACCOUNT")
USER = os.environ.get("SNOWFLAKE_USER")
PRIVATE_KEY_FILE = os.path.expanduser("~/.dbt/snowflake_rsa_key.p8")

if not ACCOUNT or not USER:
    sys.exit("Set SNOWFLAKE_ACCOUNT and SNOWFLAKE_USER first (see the comment at the top of this section).")

if len(sys.argv) != 2:
    sys.exit('Usage: python3 load_raw_data.py "/path/to/folder/with/the/csvs"')

folder = sys.argv[1]
files = sorted(glob.glob(os.path.join(folder, "**", "final_books_dataset_*.csv"), recursive=True))
if len(files) != 10:
    sys.exit(f"Expected 10 CSV files named final_books_dataset_YYYY.csv, found {len(files)} under {folder}")

print(f"Found {len(files)} files. Connecting to Snowflake...")
conn = snowflake.connector.connect(
    account=ACCOUNT,
    user=USER,
    authenticator="SNOWFLAKE_JWT",
    private_key_file=PRIVATE_KEY_FILE,
    role="ACCOUNTADMIN",
    warehouse="DBT_WH",
    database="RAW",
    schema="BOOKS",
)
cur = conn.cursor()

for path in files:
    file_name = os.path.basename(path)
    year = file_name.replace("final_books_dataset_", "").replace(".csv", "")
    table = f"FINAL_BOOKS_DATASET_{year}"

    # 1. upload the file from the Mac into the stage
    cur.execute(f"PUT 'file://{path}' @BOOKS_STAGE AUTO_COMPRESS=TRUE OVERWRITE=TRUE")

    # 2. empty the table (so re-running never duplicates rows), then load the file
    cur.execute(f"TRUNCATE TABLE {table}")
    cur.execute(f"COPY INTO {table} FROM @BOOKS_STAGE/{file_name}.gz FORCE = TRUE")

    rows = cur.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
    print(f"{table}: {rows} rows")

cur.execute("GRANT SELECT ON ALL TABLES IN SCHEMA RAW.BOOKS TO ROLE TRANSFORMER")
cur.close()
conn.close()
print("Done. Every table should show 5000 rows.")
