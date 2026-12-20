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


def import_csvs_to_mysql(
    raw_dir: Path = RAW_DIR,
    user: str = USER,
    password: str = PASSWORD,
    host: str = HOST,
    port: int = PORT,
    database: str = DATABASE,
    if_exists: str = "replace",
    raise_on_error: bool = False,
) -> dict[str, int]:
    """Create the database if needed and import all CSV files into MySQL."""
    server_url = (
        f"mysql+pymysql://{user}:{password}"
        f"@{host}:{port}/?charset=utf8mb4"
    )

    server_engine = create_engine(server_url)
    try:
        with server_engine.begin() as conn:
            conn.exec_driver_sql(
                f"CREATE DATABASE IF NOT EXISTS `{database}`"
                " CHARACTER SET utf8mb4"
            )
    finally:
        server_engine.dispose()

    db_url = (
        f"mysql+pymysql://{user}:{password}"
        f"@{host}:{port}/{database}?charset=utf8mb4"
    )
    engine = create_engine(db_url)

    csv_files = sorted(Path(raw_dir).glob("*.csv"))
    print(f"Found {len(csv_files)} CSV files")

    imported_counts: dict[str, int] = {}

    try:
        for file in csv_files:
            table_name = file.stem.lower()
            try:
                df = pd.read_csv(
                    file,
                    dtype=str,
                    keep_default_na=False,
                )

                df.to_sql(
                    name=table_name,
                    con=engine,
                    if_exists=if_exists,
                    index=False,
                    dtype={col: Text() for col in df.columns},
                )

                imported_counts[table_name] = len(df)
                print(f"SUCCESS: {table_name} ({len(df)} rows)")
            except Exception as error:
                print(f"FAILED: {table_name} - {error}")
                if raise_on_error:
                    raise
    finally:
        engine.dispose()

    print("CSV import process completed!")
    return imported_counts


if __name__ == "__main__":
    import_csvs_to_mysql()