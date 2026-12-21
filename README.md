# Northwind Capstone Pipeline

End-to-end ETL, statistical analysis, and Power BI pipeline on Northwind (`northwind_stg` and `dwh`).

## Setup & Run

1. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
2. **Configure environment:**
   Set your database connection settings in a `.env` file *(do not commit `.env` to Git)*.
3. **Run the pipeline (idempotent):**
   ```bash
   python run.py
   ```
   - **Step 1** (`python/load_csv_to_mysql.py` → `import_csvs_to_mysql()`): Stages raw Northwind CSV extracts (`stg`).
   - **Step 2** (`python/statistical_analysis.py` → `run_hypothesis_tests()`): Runs warehouse-level transformations and hypothesis tests (`dwh`).

## Data Warehouse Schema (`dwh`)

Implements a Star Schema with one central fact table and five dimension tables:

| Table | Description |
| :--- | :--- |
| `factsales` | Sales transactions |
| `dimcustomer` | Customer information |
| `dimproduct` | Product and category information |
| `dimemployee` | Employee information |
| `dimshipper` | Shipping company information |
| `dimdate` | Calendar and fiscal attributes |

## Statistical Highlights

- Discounted lines show higher order quantities than non-discounted lines ($p < 0.001$).
- Net revenue differs significantly across categories ($p < 0.001$), led by **Beverages** and **Dairy Products** in total net revenue and **Meat/Poultry** in average line value.

## Business Recommendations

- **Targeted Promotions:** Use volume-driving discounts selectively where order quantity grows without hurting net revenue margin.
- **Category Focus:** Prioritize inventory availability and merchandising for top revenue drivers (**Beverages**, **Dairy Products**) and high-average-value lines (**Meat/Poultry**).
- **Scenario Testing:** Use the Power BI What-If model to test price and discount adjustments before rolling out changes.

## Power BI

- **Report & Project:** `reports/northwind_executive_dashboard.pbix` and `reports/northwind_executive_dashboard.pbip` (with `.Report` and `.SemanticModel` folders).
- **Theme:** `reports/custom_theme_northwind_dashboard-v2.json`.
