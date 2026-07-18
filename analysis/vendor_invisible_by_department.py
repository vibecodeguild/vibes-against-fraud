"""F-020 quantification: what fraction of each department's spending is
vendor-invisible in Open FI$Cal?

Compares the complete no-vendor Spending file vs the vendor-named Vendor file
for the same month (April 2026 = FY25 P10). The 1GB Spending CSV is aggregated
straight from disk (never fully ingested); the per-department aggregate is
materialized as d_spending_by_dept_fy25p10 for reuse.

Usage: python analysis/vendor_invisible_by_department.py
"""

import sys
from pathlib import Path

import duckdb

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB = PROJECT_ROOT / "db" / "vaf.duckdb"
SPENDING_CSV = PROJECT_ROOT / "data" / "raw" / "fiscal" / "Spending_FY25P10.csv"

con = duckdb.connect(str(DB))
try:
    con.execute(f"""
        CREATE OR REPLACE TABLE d_spending_by_dept_fy25p10 AS
        SELECT agency_name, department_name,
               COUNT(*) AS txns,
               SUM(monetary_amount) AS total_spending
        FROM read_csv('{SPENDING_CSV.as_posix()}', sample_size=-1)
        GROUP BY 1, 2
    """)
    print("aggregated spending file into d_spending_by_dept_fy25p10")

    result = con.execute("""
        WITH vendor_side AS (
            SELECT department_name, SUM(monetary_amount) AS vendor_named
            FROM fiscal_vendor_transactions
            WHERE source_file = 'Vendor_FY25P10.csv'
            GROUP BY 1
        )
        SELECT s.department_name,
               ROUND(s.total_spending / 1e6, 1)                          AS all_spending_m,
               ROUND(COALESCE(v.vendor_named, 0) / 1e6, 1)               AS vendor_named_m,
               ROUND(100 * COALESCE(v.vendor_named, 0) / NULLIF(s.total_spending, 0), 1) AS pct_visible
        FROM d_spending_by_dept_fy25p10 s
        LEFT JOIN vendor_side v USING (department_name)
        WHERE s.total_spending > 100e6
        ORDER BY s.total_spending DESC
        LIMIT 30
    """).fetchall()

    print(f"\n{'department':<42} {'all $M':>10} {'named $M':>10} {'% visible':>10}")
    print("-" * 76)
    for dept, all_m, named_m, pct in result:
        print(f"{(dept or '?')[:42]:<42} {all_m:>10,.1f} {named_m:>10,.1f} {pct if pct is not None else 0:>10}")

    tot = con.execute("""
        SELECT ROUND(SUM(total_spending)/1e9, 2),
               (SELECT ROUND(SUM(monetary_amount)/1e9, 2) FROM fiscal_vendor_transactions
                WHERE source_file = 'Vendor_FY25P10.csv')
        FROM d_spending_by_dept_fy25p10
    """).fetchone()
    print(f"\nAPRIL 2026 TOTALS: all spending ${tot[0]}B vs vendor-named ${tot[1]}B "
          f"→ {round(100 * float(tot[1]) / float(tot[0]), 1)}% of dollars have a visible payee")

    cdcr = con.execute("""
        SELECT department_name, ROUND(total_spending/1e6, 1)
        FROM d_spending_by_dept_fy25p10
        WHERE lower(department_name) LIKE '%correction%' OR lower(department_name) LIKE '%rehab%'
    """).fetchall()
    print("\nCDCR check in complete spending file:", cdcr)
finally:
    con.close()
