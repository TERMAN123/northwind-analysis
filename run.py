from python.load_csv_to_mysql import import_csvs_to_mysql
from python.statistical_analysis import run_hypothesis_tests


def main() -> None:
    print("=== Step 1: Staging Raw Data (stg) ===")
    import_csvs_to_mysql()

    print("\n=== Step 2: Transforming to Data Warehouse (dw) ===")
    run_hypothesis_tests()

    print("\nPipeline completed successfully.")


if __name__ == "__main__":
    main()