import numpy as np
import pandas as pd
from scipy import stats
import statsmodels.formula.api as smf
from sqlalchemy import create_engine

DEFAULT_DB_URL = (
    "mysql+pymysql://root:root@localhost:3306/northwind_analaytics"
)

DEFAULT_QUERY = """
SELECT
    f.OrderID,
    f.UnitPrice,
    f.Quantity,
    f.Discount,
    p.ProductName,
    c.Country,
    d.FullDate,
    d.Year,
    d.Quarter,
    d.MonthName
FROM dwh.factsales f
LEFT JOIN dwh.dimproduct p ON f.ProductSK = p.ProductSK
LEFT JOIN dwh.dimcustomer c ON f.CustomerSK = c.CustomerSK
LEFT JOIN dwh.dimdate d ON f.DateSK = d.DateSK
"""


def run_hypothesis_tests(
    db_url: str = DEFAULT_DB_URL,
    query: str = DEFAULT_QUERY,
    bootstrap_samples: int = 2000,
    seed: int = 42,
) -> dict:
    """Run Mann-Whitney, Kruskal-Wallis, Chi-square, and OLS tests on DWH data."""
    engine = create_engine(db_url)
    results: dict = {}

    try:
        df = pd.read_sql(query, engine)
    finally:
        engine.dispose()

    # Net revenue: UnitPrice * Quantity * (1 - Discount)
    discount_clean = df["Discount"].fillna(0).astype(float)
    df["net_amount"] = (
        df["UnitPrice"].astype(float)
        * df["Quantity"].astype(float)
        * (1.0 - discount_clean)
    )

    # 1. Mann-Whitney U + Bootstrap CI (discounted vs non-discounted)
    discounted = df.loc[discount_clean > 0, "net_amount"].dropna()
    non_discounted = df.loc[discount_clean == 0, "net_amount"].dropna()

    if len(discounted) > 0 and len(non_discounted) > 0:
        u_stat, p_val_mw = stats.mannwhitneyu(
            discounted, non_discounted, alternative="two-sided"
        )
        rng = np.random.default_rng(seed)
        diffs = [
            np.median(rng.choice(discounted, size=len(discounted), replace=True))
            - np.median(
                rng.choice(non_discounted, size=len(non_discounted), replace=True)
            )
            for _ in range(bootstrap_samples)
        ]
        ci_low, ci_high = np.percentile(diffs, [2.5, 97.5])
        results["mann_whitney"] = {
            "u_stat": float(u_stat),
            "p_value": float(p_val_mw),
            "median_diff_ci_95": (float(ci_low), float(ci_high)),
        }
        print(
            f"Mann-Whitney U={u_stat:.1f}, p={p_val_mw:.4g}, "
            f"95% median diff CI=[{ci_low:.2f}, {ci_high:.2f}]"
        )
    else:
        results["mann_whitney"] = None
        print("Mann-Whitney skipped: missing discounted or non-discounted rows")

    # 2. Kruskal-Wallis across products
    groups = [
        g["net_amount"].dropna().to_numpy()
        for _, g in df.groupby("ProductName", dropna=True)
        if len(g) > 1
    ]
    if len(groups) >= 2:
        kw_stat, p_val_kw = stats.kruskal(*groups)
        results["kruskal_wallis"] = {
            "h_stat": float(kw_stat),
            "p_value": float(p_val_kw),
        }
        print(f"Kruskal-Wallis H={kw_stat:.2f}, p={p_val_kw:.4g}")
    else:
        results["kruskal_wallis"] = None
        print("Kruskal-Wallis skipped: fewer than 2 product groups")

    # 3. Chi-square test (discount presence vs country)
    df["has_discount"] = (discount_clean > 0).astype(int)
    ct = pd.crosstab(df["Country"].fillna("Unknown"), df["has_discount"])
    chi2, p_val_chi2, dof, _ = stats.chi2_contingency(ct)
    n_total = ct.to_numpy().sum()
    min_dim = min(ct.shape) - 1
    cramers_v = (
        float(np.sqrt(chi2 / (n_total * min_dim)))
        if n_total > 0 and min_dim > 0
        else float("nan")
    )
    results["chi_square"] = {
        "chi2": float(chi2),
        "dof": int(dof),
        "p_value": float(p_val_chi2),
        "cramers_v": cramers_v,
    }
    print(
        f"Chi2={chi2:.2f} (dof={dof}), p={p_val_chi2:.4g}, "
        f"Cramers V={cramers_v:.3f}"
    )

    # 4. OLS regression with HC3 robust SE
    model_df = df.assign(discount_clean=discount_clean).dropna(
        subset=["net_amount", "discount_clean", "Quantity"]
    )
    ols_fit = smf.ols(
        "net_amount ~ discount_clean + Quantity", data=model_df
    ).fit(cov_type="HC3")
    results["ols_summary_table"] = ols_fit.summary().tables[1].as_text()
    print(ols_fit.summary().tables[1])

    return results


if __name__ == "__main__":
    run_hypothesis_tests()