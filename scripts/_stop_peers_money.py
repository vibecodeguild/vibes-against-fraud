"""HealthRight 360 + WestCare money map + Mosaic F625 multi-year. Read-only."""
import duckdb
from pathlib import Path

DB = Path(__file__).resolve().parents[1] / "db" / "vaf.duckdb"
OUT = Path(__file__).resolve().parents[1] / "analysis" / "stop_peers_money_snapshot.txt"
c = duckdb.connect(str(DB), read_only=True)
lines = []

def p(s=""):
    print(s)
    lines.append(s)

# --- NCB concurrent reading helpers ---
p("=== CDCR NCB rows (STOP primes) — amended_amount is chain total at that approval ===")
rows = c.execute(
    """
    SELECT ncb_number, approved_on, TRIM(contractor_or_commodity) AS vendor,
           original_amount, amended_amount
    FROM contracts_ncb
    WHERE UPPER(contractor_or_commodity) LIKE '%HEALTHRIGHT%'
       OR UPPER(contractor_or_commodity) LIKE '%HEALTH RIGHT%'
       OR UPPER(contractor_or_commodity) LIKE '%WESTCARE%'
       OR UPPER(contractor_or_commodity) LIKE '%AMITY%'
       OR UPPER(contractor_or_commodity) LIKE '%EPIDAUR%'
       OR UPPER(contractor_or_commodity) LIKE '%GEO REENTRY%'
       OR UPPER(contractor_or_commodity) LIKE '%GEO GROUP%'
    ORDER BY vendor, approved_on
    """
).fetchall()
for r in rows:
    p(f"  {r[0]}  {r[1]}  {r[2][:40]:40}  orig={float(r[3] or 0):,.0f}  amd={float(r[4] or 0):,.0f}")

p()
p("=== Latest NCB per vendor (max approved_on; sum of latest amended across open tracks) ===")
# For Amity we know 3 concurrent tracks; for others take latest cluster year
for vendor_pat, label in [
    ("%HEALTHRIGHT%|%HEALTH RIGHT%", "HealthRight 360"),
    ("%WESTCARE%", "WestCare"),
    ("%EPIDAUR%|%AMITY%", "Amity/Epidaurus"),
    ("%GEO REENTRY%|%GEO GROUP%", "GEO Reentry"),
]:
    # loose: use two LIKE
    parts = vendor_pat.split("|")
    where = " OR ".join(
        f"UPPER(contractor_or_commodity) LIKE '{p}'" for p in parts
    )
    latest = c.execute(
        f"""
        WITH base AS (
          SELECT *, TRIM(contractor_or_commodity) AS vendor
          FROM contracts_ncb
          WHERE {where}
        ),
        mx AS (SELECT MAX(approved_on) AS d FROM base)
        SELECT ncb_number, approved_on, vendor, amended_amount
        FROM base, mx
        WHERE approved_on = mx.d
        ORDER BY amended_amount DESC
        """
    ).fetchall()
    total = sum(float(r[3] or 0) for r in latest)
    p(f"\n{label} latest approval date cluster: {latest[0][1] if latest else 'n/a'}  concurrent-ish sum={total:,.0f}")
    for r in latest:
        p(f"  {r[0]}  amd={float(r[3]):,.0f}  {r[2][:50]}")

p()
p("=== Grants (v_grant_awards) ===")
grows = c.execute(
    """
    SELECT RecipientName, FiscalYear, AgencyDept,
           SUM(TRY_CAST(award_amount AS DOUBLE)) AS amt, COUNT(*) AS n
    FROM v_grant_awards
    WHERE UPPER(COALESCE(RecipientName,'')) LIKE '%HEALTHRIGHT%'
       OR UPPER(COALESCE(RecipientName,'')) LIKE '%HEALTH RIGHT%'
       OR UPPER(COALESCE(RecipientName,'')) LIKE '%WESTCARE%'
       OR UPPER(COALESCE(RecipientName,'')) LIKE '%AMITY%'
       OR UPPER(COALESCE(RecipientName,'')) LIKE '%EPIDAUR%'
    GROUP BY 1,2,3
    ORDER BY 1,2
    """
).fetchall()
if not grows:
    p("  (no grant hits)")
for r in grows:
    p(f"  {str(r[0])[:45]:45} FY{r[1]} {str(r[2])[:30]:30} {float(r[3] or 0):14,.0f} n={r[4]}")

p()
p("=== FI$Cal vendor transactions (if any) ===")
# check columns
fcols = [r[0] for r in c.execute("DESCRIBE fiscal_vendor_txn_fy25p10").fetchall()]
p(f"  cols sample: {fcols[:12]}")
name_col = None
for cand in ["vendor_name", "VendorName", "VENDOR_NAME", "payee_name", "supplier_name"]:
    if cand in fcols:
        name_col = cand
        break
# find any name-like
if not name_col:
    for col in fcols:
        if "name" in col.lower() or "vendor" in col.lower() or "payee" in col.lower():
            name_col = col
            p(f"  using {name_col}")
            break

if name_col:
    amt_col = next((x for x in fcols if "amount" in x.lower() or "amt" in x.lower() or "dollar" in x.lower()), None)
    p(f"  amt_col={amt_col}")
    if amt_col:
        frows = c.execute(
            f"""
            SELECT {name_col}, SUM(TRY_CAST({amt_col} AS DOUBLE)) AS amt, COUNT(*) AS n
            FROM fiscal_vendor_txn_fy25p10
            WHERE UPPER(COALESCE(CAST({name_col} AS VARCHAR),'')) LIKE '%HEALTHRIGHT%'
               OR UPPER(COALESCE(CAST({name_col} AS VARCHAR),'')) LIKE '%HEALTH RIGHT%'
               OR UPPER(COALESCE(CAST({name_col} AS VARCHAR),'')) LIKE '%WESTCARE%'
               OR UPPER(COALESCE(CAST({name_col} AS VARCHAR),'')) LIKE '%AMITY%'
               OR UPPER(COALESCE(CAST({name_col} AS VARCHAR),'')) LIKE '%EPIDAUR%'
            GROUP BY 1 ORDER BY amt DESC NULLS LAST
            """
        ).fetchall()
        for r in frows:
            p(f"  {str(r[0])[:50]:50} {float(r[1] or 0):14,.0f} n={r[2]}")
        if not frows:
            p("  (no FI$Cal vendor hits — CDCR often absent from vendor file)")

p()
p("=== Mosaic F625 firm total by year (all clients) ===")
yrows = c.execute(
    """
    WITH mosaic_filings AS (
      SELECT FILING_ID, MAX(AMEND_ID) AS AMEND_ID
      FROM lobby_disclosure_covers
      WHERE FILER_ID = '1443877' AND FORM_TYPE = 'F625'
      GROUP BY FILING_ID
    ),
    covers AS (
      SELECT d.* FROM lobby_disclosure_covers d
      JOIN mosaic_filings m ON d.FILING_ID = m.FILING_ID AND d.AMEND_ID = m.AMEND_ID
    ),
    pays AS (
      SELECT p.*, YEAR(c.FROM_DATE) AS yr
      FROM lobby_payments p
      JOIN covers c ON p.FILING_ID = c.FILING_ID AND p.AMEND_ID = c.AMEND_ID
    )
    SELECT yr, SUM(TRY_CAST(FEES_AMT AS DOUBLE)) AS fees, COUNT(DISTINCT EMPLR_NAML) AS clients
    FROM pays GROUP BY 1 ORDER BY 1
    """
).fetchall()
for r in yrows:
    p(f"  {r[0]}  fees={float(r[1] or 0):,.0f}  distinct_clients={r[2]}")

p()
p("=== Mosaic F625 STOP trio cumulative ===")
srows = c.execute(
    """
    WITH mosaic_filings AS (
      SELECT FILING_ID, MAX(AMEND_ID) AS AMEND_ID
      FROM lobby_disclosure_covers
      WHERE FILER_ID = '1443877' AND FORM_TYPE = 'F625'
      GROUP BY FILING_ID
    ),
    covers AS (
      SELECT d.* FROM lobby_disclosure_covers d
      JOIN mosaic_filings m ON d.FILING_ID = m.FILING_ID AND d.AMEND_ID = m.AMEND_ID
    ),
    pays AS (
      SELECT p.*, c.FROM_DATE, YEAR(c.FROM_DATE) AS yr,
        CASE
          WHEN UPPER(p.EMPLR_NAML) LIKE '%AMITY%' THEN 'AMITY FOUNDATION'
          WHEN UPPER(p.EMPLR_NAML) LIKE '%HEALTH RIGHT%' OR UPPER(p.EMPLR_NAML) LIKE '%HEALTHRIGHT%' THEN 'HEALTH RIGHT 360'
          WHEN UPPER(p.EMPLR_NAML) LIKE '%WESTCARE%' THEN 'WESTCARE (all names)'
        END AS client_norm
      FROM lobby_payments p
      JOIN covers c ON p.FILING_ID = c.FILING_ID AND p.AMEND_ID = c.AMEND_ID
      WHERE UPPER(p.EMPLR_NAML) LIKE '%AMITY%'
         OR UPPER(p.EMPLR_NAML) LIKE '%HEALTH RIGHT%'
         OR UPPER(p.EMPLR_NAML) LIKE '%WESTCARE%'
    )
    SELECT client_norm, SUM(TRY_CAST(FEES_AMT AS DOUBLE)) AS fees
    FROM pays GROUP BY 1 ORDER BY fees DESC
    """
).fetchall()
for r in srows:
    p(f"  {r[0]:30} {float(r[1] or 0):12,.0f}")

OUT.write_text("\n".join(lines), encoding="utf-8")
p(f"\nWrote {OUT}")
c.close()
