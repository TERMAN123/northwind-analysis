import os
import numpy as np
import pandas as pd
from scipy import stats
import statsmodels.formula.api as smf
from sqlalchemy import create_engine

DWH_DATABASE_URL = "mysql+pymysql://root:root@localhost:3306/northwind_analaytics"
# 1. Միացում dw սխեմային
engine = create_engine(DWH_DATABASE_URL)

query = """
SELECT
    f.OrderID,
    f.UnitPrice,
    f.Quantity,
    f.Discount,
    f.Freight,
    p.ProductName,
    c.Country,
    d.FullDate,
    d.Year,
    d.Quarter,
    d.MonthName
FROM dwh.factorderdetails f
LEFT JOIN dwh.dimproduct p ON f.ProductSK = p.ProductSK
LEFT JOIN dwh.dimcustomer c ON f.CustomerSK = c.CustomerSK
LEFT JOIN dwh.dimdate d ON f.OrderDateSK = d.DateSK
"""

df = pd.read_sql(query, engine)

df["net_amount"] = (
    df["UnitPrice"].astype(float)
    * df["Quantity"].astype(float)
    * (1 - df["Discount"].fillna(0).astype(float))
)

# 2. Վարկած 1. Զեղչված vs Չզեղչված զուտ հասույթ (Mann-Whitney U + Bootstrap CI)
discounted = df.loc[df["Discount"] > 0, "net_amount"].dropna()
non_discounted = df.loc[df["Discount"] == 0, "net_amount"].dropna()

u_stat, p_val_mw = stats.mannwhitneyu(discounted, non_discounted, alternative="two-sided")

rng = np.random.default_rng(42)
diffs = [
    np.median(rng.choice(discounted, size=len(discounted), replace=True))
    - np.median(rng.choice(non_discounted, size=len(non_discounted), replace=True))
    for _ in range(2000)
]
ci_low, ci_high = np.percentile(diffs, [2.5, 97.5])

print(f"Mann-Whitney U={u_stat:.1f}, p={p_val_mw:.4g}, 95% median diff CI=[{ci_low:.2f}, {ci_high:.2f}]")

# Վարկած 2 (այլընտրանք). Ապրանքների միջև զուտ հասույթի տարբերություն (Kruskal-Wallis)
groups = [
    g["net_amount"].dropna().values
    for _, g in df.groupby("ProductName")
    if len(g) > 1
]
kw_stat, p_val_kw = stats.kruskal(*groups)
print(f"Kruskal-Wallis H={kw_stat:.2f}, p={p_val_kw:.4g}")

# 4. Վարկած 3. Խի-քառակուսի թեստ (Զեղչի առկայություն vs Երկիր)
df["has_discount"] = (df["Discount"] > 0).astype(int)
ct = pd.crosstab(df["Country"].fillna("Unknown"), df["has_discount"])
chi2, p_val_chi2, dof, _ = stats.chi2_contingency(ct)
n_total = ct.to_numpy().sum()
min_dim = min(ct.shape) - 1
cramers_v = np.sqrt(chi2 / (n_total * min_dim)) if min_dim > 0 else np.nan
print(f"Chi2={chi2:.2f} (dof={dof}), p={p_val_chi2:.4g}, Cramers V={cramers_v:.3f}")

# 5. Ռեգրեսիա. Net Amount ~ Discount + Quantity + Category
model_df = df.dropna(subset=["net_amount", "Discount", "Quantity"]).copy()
ols_fit = smf.ols("net_amount ~ Discount + Quantity", data=model_df).fit(cov_type="HC3")
print(ols_fit.summary().tables[1])