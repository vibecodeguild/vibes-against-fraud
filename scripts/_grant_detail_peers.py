import duckdb
from pathlib import Path
c = duckdb.connect(str(Path(__file__).resolve().parents[1] / "db" / "vaf.duckdb"), read_only=True)
rows = c.execute(
    """
    SELECT FiscalYear, AgencyDept, ProjectTitle, RecipientName, award_amount, ProjectStatus
    FROM v_grant_awards
    WHERE UPPER(COALESCE(RecipientName,'')) LIKE '%HEALTHRIGHT%'
       OR UPPER(COALESCE(RecipientName,'')) LIKE '%HEALTH RIGHT%'
       OR UPPER(COALESCE(RecipientName,'')) LIKE '%WESTCARE%'
    ORDER BY TRY_CAST(award_amount AS DOUBLE) DESC NULLS LAST
    """
).fetchall()
for r in rows:
    print(f"{str(r[3])[:45]:45} FY{r[0]} amt={float(r[4] or 0):,.0f}")
    print(f"  {r[1]} | {str(r[2])[:100]}")
    print(f"  status={r[5]}")
    print()
c.close()
