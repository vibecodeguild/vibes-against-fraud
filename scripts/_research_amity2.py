"""Deeper local-DB rollups for Amity / Epidaurus."""
import sys

import duckdb

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
con = duckdb.connect("db/vaf.duckdb", read_only=True)

print("=== ALL NCB ROWS (ordered) ===")
rows = con.execute(
    """
    SELECT ncb_number, ncb_type, approved_on, requesting_org,
           contractor_or_commodity, original_amount, amended_amount, acquisition_type,
           amended_amount - original_amount AS delta
    FROM contracts_ncb
    WHERE contractor_or_commodity ILIKE '%amity%' OR contractor_or_commodity ILIKE '%epidaurus%'
    ORDER BY approved_on, ncb_number
    """
).fetchall()
for r in rows:
    print(r)

print("\nLatest-looking amended totals (max amended per original-amount chain is ambiguous);")
print("sum of DISTINCT latest approvals by date 2025-03-05:")
print(
    con.execute(
        """
        SELECT SUM(amended_amount), SUM(original_amount), COUNT(*)
        FROM contracts_ncb
        WHERE contractor_or_commodity ILIKE '%amity%'
          AND approved_on = DATE '2025-03-05'
        """
    ).fetchall()
)

print("\nAll-time sum of amended_amount (OVERCOUNTS chains):")
print(
    con.execute(
        """
        SELECT SUM(original_amount), SUM(amended_amount), COUNT(*)
        FROM contracts_ncb
        WHERE contractor_or_commodity ILIKE '%amity%'
        """
    ).fetchall()
)

print("\n=== PO totals ===")
print(
    con.execute(
        """
        SELECT fiscal_year,
               COUNT(*) AS lines,
               SUM(TRY_CAST(replace(replace(total_price, '$',''), ',','') AS DOUBLE)) AS total
        FROM purchase_orders_2012_2015
        WHERE supplier_name ILIKE '%amity%' OR supplier_name ILIKE '%epidaurus%'
        GROUP BY 1 ORDER BY 1
        """
    ).fetchall()
)

print("\nAcquisition methods:")
print(
    con.execute(
        """
        SELECT acquisition_method, COUNT(*),
               SUM(TRY_CAST(replace(replace(total_price, '$',''), ',','') AS DOUBLE))
        FROM purchase_orders_2012_2015
        WHERE supplier_name ILIKE '%amity%' OR supplier_name ILIKE '%epidaurus%'
        GROUP BY 1
        """
    ).fetchall()
)

print("\n=== GRANT DETAIL FULL ===")
for t in ["grant_awards_2022_2023", "grant_awards_2023_2024", "grant_awards_2024_2025"]:
    rows = con.execute(
        f"""
        SELECT * FROM "{t}"
        WHERE RecipientName ILIKE '%amity%' OR RecipientName ILIKE '%epidaurus%'
           OR RecipientName ILIKE '%epidaraus%' OR ProjectTitle ILIKE '%amity%'
        """
    ).fetchall()
    cols = [d[0] for d in con.description]
    for r in rows:
        d = dict(zip(cols, r))
        print("---", t)
        for k in [
            "AgencyDept",
            "ProjectTitle",
            "RecipientName",
            "TotalAwardAmount",
            "TotalAwardUsed",
            "ProjectStartDate",
            "ProjectEndDate",
            "ProjectAbstract",
            "CountiesServed",
        ]:
            if k in d:
                print(f"  {k}: {d[k]}")

print("\n=== S&I list amity? ===")
try:
    print(
        con.execute(
            """
            SELECT * FROM medical_suspended_ineligible
            WHERE CAST(columns(*) AS VARCHAR) ILIKE '%amity%'
            LIMIT 5
            """
        ).fetchall()
    )
except Exception as e:
    # try name columns
    cols = [r[0] for r in con.execute("DESCRIBE medical_suspended_ineligible").fetchall()]
    print("cols", cols)
    for c in cols:
        n = con.execute(
            f'SELECT COUNT(*) FROM medical_suspended_ineligible WHERE CAST("{c}" AS VARCHAR) ILIKE ?',
            ["%amity%"],
        ).fetchone()[0]
        if n:
            print(c, n)

print("\n=== NCB rank: top contractors by sum latest? all amended ===")
print(
    con.execute(
        """
        SELECT contractor_or_commodity,
               COUNT(*) AS ncb_rows,
               SUM(amended_amount) AS sum_amended,
               MAX(amended_amount) AS max_amended
        FROM contracts_ncb
        GROUP BY 1
        ORDER BY sum_amended DESC NULLS LAST
        LIMIT 15
        """
    ).fetchall()
)

con.close()
