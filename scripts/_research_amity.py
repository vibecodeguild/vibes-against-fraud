"""Search local DuckDB for Amity / Epidaurus / Bond."""
import sys

import duckdb

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

con = duckdb.connect("db/vaf.duckdb", read_only=True)
tables = [
    r[0]
    for r in con.execute(
        "SELECT table_name FROM information_schema.tables WHERE table_schema='main'"
    ).fetchall()
]
patterns = ["%amity%", "%epidaurus%", "%doug bond%"]

for t in tables:
    cols = [r[0] for r in con.execute(f'DESCRIBE "{t}"').fetchall()]
    for col in cols:
        for pat in patterns:
            try:
                n = con.execute(
                    f'SELECT COUNT(*) FROM "{t}" WHERE CAST("{col}" AS VARCHAR) ILIKE ?',
                    [pat],
                ).fetchone()[0]
            except Exception:
                continue
            if not n:
                continue
            print(f"\n=== HIT {t}.{col}  pattern={pat}  n={n} ===")
            try:
                rows = con.execute(
                    f'SELECT * FROM "{t}" WHERE CAST("{col}" AS VARCHAR) ILIKE ? LIMIT 8',
                    [pat],
                ).fetchall()
                col_names = [d[0] for d in con.description]
                print("cols:", col_names)
                for row in rows:
                    print(dict(zip(col_names, row)))
            except Exception as e:
                print("row fetch err", e)

# grant awards specifically
print("\n\n==== GRANT AWARDS AMITY DETAIL ====")
for t in ["grant_awards_2022_2023", "grant_awards_2023_2024", "grant_awards_2024_2025"]:
    try:
        rows = con.execute(
            f"""
            SELECT FiscalYear, AgencyDept, ProjectTitle, RecipientName, RecipientType,
                   TotalAwardAmount, TotalAwardUsed, ProjectStartDate, ProjectEndDate,
                   GeographicLocationServed, CountiesServed
            FROM "{t}"
            WHERE RecipientName ILIKE '%amity%' OR RecipientName ILIKE '%epidaurus%'
               OR ProjectTitle ILIKE '%amity%' OR ProjectAbstract ILIKE '%amity%'
            """
        ).fetchall()
        print(t, "hits", len(rows))
        for r in rows:
            print(r)
    except Exception as e:
        print(t, e)

print("\n\n==== NCB / PO ====")
for q in [
    "SELECT * FROM contracts_ncb WHERE \"Contractor or Commodity\" ILIKE '%amity%' OR \"Contractor or Commodity\" ILIKE '%epidaurus%' OR \"Requesting Organization\" ILIKE '%amity%'",
    "SELECT \"Department Name\", \"Supplier Name\", \"Acquisition Method\", \"Total Price\", \"Item Description\", \"Fiscal Year\" FROM purchase_orders_2012_2015 WHERE \"Supplier Name\" ILIKE '%amity%' OR \"Supplier Name\" ILIKE '%epidaurus%' LIMIT 20",
    "SELECT * FROM dgs_leases WHERE Lessor_Name ILIKE '%amity%' OR Lessor_Name ILIKE '%epidaurus%' OR Agency ILIKE '%amity%' OR Structure_Name ILIKE '%amity%'",
]:
    try:
        rows = con.execute(q).fetchall()
        print(q[:80], "->", len(rows))
        for r in rows[:15]:
            print(r)
    except Exception as e:
        print("err", e)

con.close()
