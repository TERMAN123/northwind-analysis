
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, Text

# Project paths
PROJECT_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = PROJECT_DIR / "data" / "raw"

# MySQL connection settings
USER = "root"
PASSWORD = "root"
HOST = "localhost"
PORT = 3306
DATABASE = "northwind_analaytics"

# Create database if it doesn't exist
server_url = (
    f"mysql+pymysql://{USER}:{PASSWORD}"
    f"@{HOST}:{PORT}/?charset=utf8mb4"
)

server_engine = create_engine(server_url)

with server_engine.begin() as conn:
    conn.exec_driver_sql(
        f"CREATE DATABASE IF NOT EXISTS {DATABASE}"
        " CHARACTER SET utf8mb4"
    )

server_engine.dispose()

# Connect to Northwind database
db_url = (
    f"mysql+pymysql://{USER}:{PASSWORD}"
    f"@{HOST}:{PORT}/{DATABASE}?charset=utf8mb4"
)

engine = create_engine(db_url)

# Find all CSV files
csv_files = list(RAW_DIR.glob("*.csv"))

print(f"Found {len(csv_files)} CSV files")

for file in csv_files:
    table_name = file.stem.lower()

    try:
        # Read CSV, preserving raw values as strings
        df = pd.read_csv(
            file,
            dtype=str,
            keep_default_na=False
        )

        # Import CSV into MySQL
        df.to_sql(
            name=table_name,
            con=engine,
            if_exists="replace",
            index=False,
            dtype={col: Text() for col in df.columns}
        )

        print(
            f"SUCCESS: {table_name} "
            f"({len(df)} rows)"
        )

    except Exception as error:
        print(f"FAILED: {table_name} - {error}")

engine.dispose()

print("CSV import process completed!")
