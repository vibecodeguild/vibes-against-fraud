"""Scout data.ca.gov (CKAN) for high-value fraud/waste datasets."""
import json
import sys
import urllib.parse
import urllib.request

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

BASE = "https://data.ca.gov/api/3/action"


def ckan(action, **params):
    q = "&".join(f"{k}={urllib.parse.quote(str(v))}" for k, v in params.items())
    url = f"{BASE}/{action}?{q}"
    with urllib.request.urlopen(url, timeout=90) as r:
        return json.load(r)["result"]


def formats(pkg):
    return sorted({(r.get("format") or "").upper() for r in pkg.get("resources", []) if r.get("format")})


def org_name(pkg):
    o = pkg.get("organization") or {}
    return o.get("title") or o.get("name") or "?"


def show_results(label, res, limit=12):
    print(f"\n=== {label} (total ~{res['count']}) ===")
    for p in res["results"][:limit]:
        title = (p.get("title") or "")[:100]
        print(f"  name: {p['name']}")
        print(f"    title: {title}")
        print(f"    org: {org_name(p)} | formats: {', '.join(formats(p))[:80]}")
        print(f"    notes: {(p.get('notes') or '')[:160].replace(chr(10), ' ')}")


QUERIES = [
    "grant award",
    "grants portal",
    "contract",
    "procurement",
    "sole source",
    "no bid",
    "SCPRS",
    "FI$Cal",
    "expenditure",
    "vendor payment",
    "purchase order",
    "budget",
    "Medi-Cal",
    "Medicaid",
    "provider payment",
    "lobbying",
    "campaign contribution",
    "salary payroll",
    "travel reimbursement",
    "state controller",
    "department of general services",
    "Caltrans contract",
    "stimulus relief",
    "COVID relief spending",
]

seen = set()
all_hits = []

for q in QUERIES:
    res = ckan("package_search", q=q, rows=15)
    show_results(f"QUERY: {q}", res, limit=10)
    for p in res["results"]:
        if p["name"] not in seen:
            seen.add(p["name"])
            all_hits.append(p)

# Also try tag/group filters for government finance-ish orgs
print("\n\n========== TOP ORGS BY DATASET COUNT ==========")
orgs = ckan("organization_list", all_fields="true", limit=200)
# sort by package_count if present
ranked = sorted(orgs, key=lambda o: o.get("package_count") or 0, reverse=True)
for o in ranked[:40]:
    print(f"  {o.get('package_count', 0):4d}  {o.get('title') or o.get('name')}")

# Search packages that look finance/spending related by title keywords
print("\n\n========== TITLE KEYWORD SCAN (broader) ==========")
TITLE_KEYWORDS = [
    "award",
    "contract",
    "procurement",
    "expenditure",
    "payment",
    "grant",
    "budget",
    "vendor",
    "purchase",
    "payroll",
    "salary",
    "spending",
    "invoice",
    "claim",
    "reimbursement",
    "allocation",
    "fund",
    "FI$Cal",
    "SCPRS",
    "Medi-Cal",
    "lobby",
    "contribution",
]

keyword_hits = {}
for kw in TITLE_KEYWORDS:
    res = ckan("package_search", q=f'title:"{kw}"', rows=5)
    keyword_hits[kw] = res["count"]
    print(f"  title contains '{kw}': ~{res['count']}")

# Dump unique high-interest packages as JSON summary for later
print(f"\n\n========== UNIQUE PACKAGES FROM QUERY SWEEP: {len(all_hits)} ==========")
# Rank by presence of CSV and fraud-relevant title words
fraud_terms = (
    "grant", "contract", "procure", "expend", "payment", "vendor", "budget",
    "medi-cal", "medicaid", "purchase", "salary", "payroll", "lobby",
    "award", "spending", "claim", "invoice", "sole", "bid", "scprs", "fi$cal",
    "controller", "travel", "reimburse", "stimulus", "relief", "provider",
)


def score(p):
    t = ((p.get("title") or "") + " " + (p.get("notes") or "")).lower()
    s = sum(1 for term in fraud_terms if term in t)
    fmts = formats(p)
    if "CSV" in fmts:
        s += 3
    if "XLSX" in fmts or "XLS" in fmts:
        s += 1
    return s


ranked_pkgs = sorted(all_hits, key=score, reverse=True)
print("\nTop 40 by relevance score:")
for p in ranked_pkgs[:40]:
    print(f"  [{score(p):2d}] {p['name']}")
    print(f"       {p.get('title', '')[:100]}")
    print(f"       {org_name(p)} | {', '.join(formats(p))[:60]}")
