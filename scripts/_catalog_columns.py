"""Sample columns / row counts from CKAN datastore for top candidates."""
import json
import sys
import urllib.parse
import urllib.request

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

BASE = "https://data.ca.gov/api/3/action"


def ckan(action, **params):
    data = urllib.parse.urlencode(params).encode()
    # use POST for some, GET for others
    if action in ("datastore_search",):
        url = f"{BASE}/{action}"
        req = urllib.request.Request(url, data=data, method="POST")
        req.add_header("Content-Type", "application/x-www-form-urlencoded")
    else:
        q = "&".join(f"{k}={urllib.parse.quote(str(v))}" for k, v in params.items())
        url = f"{BASE}/{action}?{q}"
        req = urllib.request.Request(url)
    with urllib.request.urlopen(req, timeout=90) as r:
        body = json.load(r)
        if not body.get("success"):
            raise RuntimeError(body)
        return body["result"]


PACKAGES = [
    "purchase-order-data",
    "dgs-approved-non-competitive-bids",
    "dgs-procurement-division-personal-protective-equipment-purchase",
    "marketing-and-outreach-advertising-materials-purchase-report",
    "california-grants-portal-grant-awards-2024-2025",
    "california-grants-portal-grant-awards-2023-2024",
    "california-grants-portal-grant-awards-2022-2023",
    "california-grants-portal",
    "provider-suspended-and-ineligible-list-si-list",
    "profile-of-enrolled-medi-cal-fee-for-service-ffs-providers",
    "healthcare-payments-data-hpd-services-report",
    "healthcare-payments-data-hpd-fee-for-service-drug-costs",
    "healthcare-payments-data-snapshot",
    "ehr-incentive-program-payments-hospitals",
    "ehr-incentive-program-payments-providers",
    "medi-cal-managed-care-capitation-rates-by-managed-care-plan-models",
    "city-expenditures",
    "county-expenditures",
    "special-districts-expenditures",
    "street-expenditures",
    "road-expenditures",
    "california-affordable-housing-and-sustainable-communities",
    "sustainable-agricultural-land-conservation-program-awards-salc",
    "lease",
    "leaseuse",
    "directory-of-service-providers1",
    "unemployment-insurance-program-monthly-claims-data-for-california",
    "disability-insurance-di-monthly-data",
    "paid-family-leave-pfl-monthly-data",
    "total-construction-cost-of-healthcare-projects",
    "hospital-chargemasters",
    "swpao-contracts",
    "etp-covid-19-contracts",
    "dwc-covid-19-claims",
]


def main():
    for name in PACKAGES:
        print(f"\n{'='*70}\n{name}")
        try:
            p = ckan("package_show", id=name)
        except Exception as e:
            print(f"  package_show error: {e}")
            continue
        print(f"  TITLE: {p.get('title')}")
        org = (p.get("organization") or {}).get("title", "?")
        print(f"  ORG: {org}")
        notes = (p.get("notes") or "").replace("\n", " ")
        import re
        notes = re.sub(r"<[^>]+>", " ", notes)
        notes = re.sub(r"\s+", " ", notes).strip()[:350]
        print(f"  NOTES: {notes}")
        print(f"  MODIFIED: {p.get('metadata_modified')}")

        for r in p.get("resources", []):
            fmt = (r.get("format") or "").upper()
            rid = r.get("id")
            rname = r.get("name") or ""
            url = r.get("url") or ""
            size = r.get("size")
            size_s = f"{int(size)/1_000_000:.2f} MB" if size else "?"
            print(f"  RESOURCE [{fmt}] {rname[:70]} size={size_s}")
            print(f"    id={rid}")
            print(f"    url={url[:120]}")
            if r.get("datastore_active"):
                try:
                    ds = ckan("datastore_search", resource_id=rid, limit=2)
                    total = ds.get("total")
                    fields = [f["id"] for f in ds.get("fields", [])]
                    print(f"    DATASTORE rows≈{total:,} cols={len(fields)}")
                    print(f"    COLUMNS: {fields[:40]}")
                    if len(fields) > 40:
                        print(f"    ... +{len(fields)-40} more")
                    # sample first record keys/values briefly
                    records = ds.get("records") or []
                    if records:
                        sample = {k: records[0].get(k) for k in fields[:12] if k != "_id"}
                        print(f"    SAMPLE: {sample}")
                except Exception as e:
                    print(f"    datastore_search failed: {e}")


if __name__ == "__main__":
    main()
