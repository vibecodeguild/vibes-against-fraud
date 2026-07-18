"""Pull detailed metadata for shortlist candidate packages on data.ca.gov."""
import json
import sys
import urllib.parse
import urllib.request

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

BASE = "https://data.ca.gov/api/3/action"

CANDIDATES = [
    # Grants
    "california-grants-portal-grant-awards-2024-2025",
    "california-grants-portal-grant-awards-2023-2024",
    "california-grants-portal-grant-awards-2022-2023",
    "california-grants-portal",
    "california-affordable-housing-and-sustainable-communities",
    "cal-fire-awarded-grant-projects",
    "watershed-restoration-grant-awards-cdfw-ds26631",
    # Contracts / procurement
    "purchase-order-data",
    "dgs-procurement-division-personal-protective-equipment-purchase",
    "marketing-and-outreach-advertising-materials-purchase-report",
    "swpao-contracts",
    "etp-covid-19-contracts",
    # Medi-Cal / health payments
    "provider-suspended-and-ineligible-list-si-list",
    "profile-of-enrolled-medi-cal-fee-for-service-ffs-providers",
    "healthcare-payments-data-hpd-services-report",
    "ehr-incentive-program-payments-hospitals",
    "ehr-incentive-program-payments-providers",
    "federally-qualified-health-center-wrap-payment-and-managed-care-encounter",
    "medi-cal-managed-care-capitation-rates-senior-care-action-network-scan",
    "medi-cal-enrollment-by-eligibility-group",
    "abortion-related-services-funded-by-medi-cal-calendar-years-2014-2023",
    "medical-dental-ffs-provider-listing",
    "medi-cal-managed-care-provider-listing",
    # Labor / claims / social
    "unemployment-insurance-program-monthly-claims-data-for-california",
    # Other spending-ish
    "california-women-infants-and-children-program-redemption-by-county",
    "public-hospital-redesign-and-incentives-in-medi-cal-prime-program-demonstration-year-11-demonstration-year-15",
]


def ckan(action, **params):
    q = "&".join(f"{k}={urllib.parse.quote(str(v))}" for k, v in params.items())
    url = f"{BASE}/{action}?{q}"
    with urllib.request.urlopen(url, timeout=90) as r:
        return json.load(r)["result"]


def search_more():
    """Find additional finance/spending packages we may have missed."""
    extra_queries = [
        "State Controller expenditure",
        "Department of Finance budget",
        "Caltrans project cost",
        "bond expenditure",
        "tax credit award",
        "housing award",
        "LIHTC",
        "community development block",
        "emergency rental",
        "stimulus",
        "CARES",
        "ARPA",
        "disaster recovery payment",
        "workers compensation",
        "disability insurance",
        "child care subsidy",
        "CalWORKs",
        "CalFresh",
        "In-Home Supportive Services",
        "IHSS",
        "provider directory",
        "capitation rate",
        "drug rebate",
        "pharmacy claim",
        "hospital payment",
        "DGS",
        "Department of General Services",
        "State Contracts Register",
        "IT project cost",
        "technology project",
        "capital outlay",
        "lease agreement",
        "real property",
        "surplus property sale",
        "settlement payment",
        "judgment",
    ]
    seen = set()
    hits = []
    for q in extra_queries:
        res = ckan("package_search", q=q, rows=10)
        for p in res["results"]:
            if p["name"] not in seen:
                seen.add(p["name"])
                hits.append((q, p))
    print("\n========== EXTRA SEARCH HITS ==========")
    for q, p in hits:
        fmts = sorted({(r.get("format") or "").upper() for r in p.get("resources", [])})
        title = (p.get("title") or "")[:90]
        notes = (p.get("notes") or "").replace("\n", " ")[:140]
        # filter noise: skip pure GIS/monitoring unless payment/award/spend related
        t = (title + " " + notes).lower()
        spendish = any(
            k in t
            for k in (
                "award", "payment", "expend", "contract", "grant", "budget",
                "procure", "purchase", "cost", "fund", "rate", "claim",
                "subsidy", "rebate", "settlement", "vendor", "provider",
                "capitation", "salary", "wage", "tax credit", "stimulus",
                "relief", "cares", "arpa", "lease", "project",
            )
        )
        if not spendish:
            continue
        print(f"  [{q}] {p['name']}")
        print(f"      {title}")
        print(f"      formats: {', '.join(fmts)[:70]}")
        print(f"      {notes}")


def detail(name):
    try:
        p = ckan("package_show", id=name)
    except Exception as e:
        print(f"\n## {name}\n  ERROR: {e}")
        return

    print(f"\n## {p.get('title')}")
    print(f"  slug: {p['name']}")
    org = (p.get("organization") or {}).get("title", "?")
    print(f"  org: {org}")
    print(f"  metadata_modified: {p.get('metadata_modified')}")
    notes = (p.get("notes") or "").replace("\n", " ")
    # strip simple html tags roughly
    import re
    notes = re.sub(r"<[^>]+>", " ", notes)
    notes = re.sub(r"\s+", " ", notes).strip()
    print(f"  notes: {notes[:400]}")
    print(f"  tags: {', '.join(t.get('name','') for t in p.get('tags',[])[:15])}")
    print("  resources:")
    for r in p.get("resources", []):
        fmt = (r.get("format") or "").upper()
        size = r.get("size")
        size_s = f"{int(size)/1_000_000:.1f} MB" if size else "?"
        url = r.get("url") or ""
        name_r = r.get("name") or r.get("description") or ""
        print(f"    - [{fmt}] {name_r[:80]} | size={size_s}")
        print(f"      url: {url[:140]}")
        # datastore?
        if r.get("datastore_active"):
            print("      datastore_active: True")


def main():
    search_more()
    print("\n\n========== CANDIDATE DETAILS ==========")
    for name in CANDIDATES:
        detail(name)

    # Also list all packages from key orgs
    print("\n\n========== PACKAGES BY KEY ORGS ==========")
    for org in [
        "california-department-of-general-services",
        "california-state-controllers-office",
        "california-department-of-finance",
        "california-department-of-health-care-services",
        "california-state-library",
        "department-of-health-care-access-and-information",
        "california-employment-development-department",
        "caltrans",
        "california-department-of-housing-and-community-development",
        "california-governors-office-of-business-and-economic-development",
    ]:
        try:
            res = ckan("package_search", fq=f"organization:{org}", rows=50)
        except Exception as e:
            print(f"\nORG {org}: error {e}")
            continue
        print(f"\nORG {org} (~{res['count']}):")
        for p in res["results"]:
            fmts = sorted({(r.get("format") or "").upper() for r in p.get("resources", [])})
            print(f"  - {p['name'][:70]} | {', '.join(fmts)[:40]}")
            print(f"    {(p.get('title') or '')[:90]}")


if __name__ == "__main__":
    main()
