"""Map Amity NCB amendment chains and compare to STOP PA5 budget."""
import duckdb
from pathlib import Path
from collections import defaultdict

DB = Path(__file__).resolve().parents[1] / "db" / "vaf.duckdb"
OUT = Path(__file__).resolve().parents[1] / "analysis" / "amity_ncb_track_map.txt"
c = duckdb.connect(str(DB), read_only=True)
lines = []

def p(s=""):
    print(s)
    lines.append(s)

rows = c.execute(
    """
    SELECT ncb_number, ncb_type, approved_on, requesting_org,
           TRIM(contractor_or_commodity) AS vendor,
           TRY_CAST(original_amount AS DOUBLE) AS orig,
           TRY_CAST(amended_amount AS DOUBLE) AS amd,
           acquisition_type
    FROM contracts_ncb
    WHERE UPPER(contractor_or_commodity) LIKE '%EPIDAUR%'
       OR UPPER(contractor_or_commodity) LIKE '%AMITY%'
    ORDER BY approved_on, ncb_number
    """
).fetchall()

p("=== ALL AMITY/EPIDAURUS NCB ROWS ===")
for r in rows:
    p(f"{r[0]:14} {r[1] or '':8} {r[2]}  orig={r[5] or 0:14,.2f}  amd={r[6] or 0:14,.2f}  delta={(r[6] or 0)-(r[5] or 0):14,.2f}  {r[7]}")

# Chain detection: original of later ≈ amended of earlier
p()
p("=== CHAIN LINKING (orig of B ≈ amd of A within $1) ===")
by_num = {r[0]: r for r in rows}
# sort by approved date then amount
sorted_rows = sorted(rows, key=lambda r: (r[2] or "", r[6] or 0))
chains = []  # list of lists of ncb_numbers
used = set()

def find_children(parent):
    kids = []
    pamd = parent[6]
    if pamd is None:
        return kids
    for r in rows:
        if r[0] == parent[0] or r[0] in used:
            continue
        if r[5] is not None and abs(r[5] - pamd) < 1.0:
            kids.append(r)
    return kids

# Greedy: start from earliest unlinked, follow
for r in sorted_rows:
    if r[0] in used:
        continue
    chain = [r]
    used.add(r[0])
    cur = r
    while True:
        kids = find_children(cur)
        if not kids:
            break
        # prefer earliest approved among matches
        kids.sort(key=lambda x: (x[2] or "", x[0]))
        nxt = kids[0]
        if nxt[0] in used:
            break
        chain.append(nxt)
        used.add(nxt[0])
        cur = nxt
    chains.append(chain)

# Also reverse-link orphans that match as parents of something already chained
p(f"Found {len(chains)} chains ({sum(len(ch) for ch in chains)} rows)")

for i, ch in enumerate(sorted(chains, key=lambda ch: -(ch[-1][6] or 0)), 1):
    p()
    p(f"--- TRACK {i} ({len(ch)} rows) ---")
    for r in ch:
        p(f"  {r[2]}  {r[0]:14}  orig={r[5] or 0:14,.2f} → amd={r[6] or 0:14,.2f}")
    first, last = ch[0], ch[-1]
    p(f"  GROWTH: {first[5] or first[6] or 0:,.0f} → {last[6] or 0:,.0f}  "
      f"({(last[6] or 0)/(first[5] or first[6] or 1):.1f}x)  "
      f"span {first[2]} → {last[2]}")

# Concurrent = latest approval date cluster
latest = max(r[2] for r in rows if r[2])
p()
p(f"=== LATEST APPROVAL CLUSTER: {latest} ===")
latest_rows = [r for r in rows if r[2] == latest]
conc = sum(r[6] or 0 for r in latest_rows)
p(f"Rows: {len(latest_rows)}  concurrent sum amended = ${conc:,.2f}")
for r in latest_rows:
    p(f"  {r[0]}  ${r[6]:,.2f}")

# Compare to STOP
STOP_PA5_TOTAL = 121_915_517.12
STOP_PA5_ANNUAL_AVG = STOP_PA5_TOTAL / 5
p()
p("=== VS STOP PA5 EXHIBIT B-2 ===")
p(f"STOP PA5 TOTAL AGREEMENT (5 yrs thru Jun 2023): ${STOP_PA5_TOTAL:,.2f}")
p(f"STOP PA5 avg annual: ${STOP_PA5_ANNUAL_AVG:,.2f}")
p(f"NCB concurrent (latest cluster): ${conc:,.2f}")
p(f"NCB concurrent / STOP PA5 total: {conc/STOP_PA5_TOTAL:.2f}x")
p(f"NCB concurrent / STOP PA5 annual: {conc/STOP_PA5_ANNUAL_AVG:.1f} years of PA5 at avg rate")

# NCB at dates near STOP term
p()
p("=== NCB STATE AT STOP MILESTONES ===")
for label, cutoff in [
    ("end FY18/19 (2019-06-30)", "2019-06-30"),
    ("mid-2021 (peers last NCB)", "2021-07-02"),
    ("STOP B-2 end (2023-06-30)", "2023-06-30"),
    ("latest (2025-03-05)", "2025-12-31"),
]:
    # take max amended per chain as of cutoff - approximate: for each chain, last row with approved_on <= cutoff
    from datetime import date
    y, m, d = map(int, cutoff.split("-"))
    cut = date(y, m, d)
    active = []
    for ch in chains:
        last = None
        for r in ch:
            if r[2] and r[2] <= cut:
                last = r
        if last:
            active.append(last)
    s = sum(r[6] or 0 for r in active)
    p(f"  As of {label}: {len(active)} active chain tips, sum amended=${s:,.0f}")
    for r in sorted(active, key=lambda x: -(x[6] or 0)):
        p(f"    {r[0]}  ${r[6]:,.0f}  (approved {r[2]})")

# Other DRP signals in DB
p()
p("=== OTHER AMITY SIGNALS IN DB ===")
# grants
g = c.execute(
    """
    SELECT FiscalYear, AgencyDept, ProjectTitle, award_amount
    FROM v_grant_awards
    WHERE UPPER(COALESCE(RecipientName,'')) LIKE '%EPIDAUR%'
       OR UPPER(COALESCE(RecipientName,'')) LIKE '%AMITY%'
    ORDER BY TRY_CAST(award_amount AS DOUBLE) DESC NULLS LAST
    """
).fetchall()
p("Grants:")
for r in g:
    p(f"  FY{r[0]} {r[1][:40]:40} ${float(r[3] or 0):14,.0f}  {str(r[2])[:50]}")

# ncb_type distribution
p()
p("NCB types:")
for r in c.execute(
    """
    SELECT ncb_type, COUNT(*), SUM(TRY_CAST(amended_amount AS DOUBLE))
    FROM contracts_ncb
    WHERE UPPER(contractor_or_commodity) LIKE '%EPIDAUR%'
    GROUP BY 1
    """
).fetchall():
    p(f"  {r[0]!r}: n={r[1]} sum_amd={r[2]:,.0f}")

OUT.write_text("\n".join(lines), encoding="utf-8")
p(f"\nWrote {OUT}")
c.close()
