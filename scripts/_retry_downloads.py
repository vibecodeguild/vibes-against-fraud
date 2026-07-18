"""Retry SCO + Medi-Cal FFS downloads with alternate URLs/headers."""
from __future__ import annotations

import sys
import time
import urllib.request
from pathlib import Path

import duckdb

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

RAW = Path(__file__).resolve().parent.parent / "data" / "raw"
DB = Path(__file__).resolve().parent.parent / "db" / "vaf.duckdb"

BROWSER = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
    ),
    "Accept": "text/csv,application/zip,*/*",
}


def try_get(url: str, dest: Path) -> bool:
    print(f"GET {url[:130]}")
    try:
        req = urllib.request.Request(url, headers=BROWSER)
        with urllib.request.urlopen(req, timeout=600) as resp:
            data = resp.read()
        if len(data) < 200 and b"Service Temporarily" in data:
            print(f"  FAIL short/error body ({len(data)} bytes)")
            return False
        dest.write_bytes(data)
        print(f"  OK {len(data):,} bytes -> {dest.name}")
        return True
    except Exception as e:
        print(f"  FAIL {e}")
        return False


def main() -> None:
    con = duckdb.connect(str(DB), read_only=True)

    # Medi-Cal FFS providers
    dest = RAW / "medi_cal_ffs_providers.csv"
    if not dest.exists() or dest.stat().st_size == 0:
        urls = con.execute(
            """
            SELECT url, resource_name, format
            FROM catalog_resources
            WHERE dataset_name = 'profile-of-enrolled-medi-cal-fee-for-service-ffs-providers'
            ORDER BY CASE WHEN resource_name LIKE '%Enrolled Medi-Cal%' THEN 0
                          WHEN upper(format) = 'CSV' THEN 1
                          ELSE 2 END
            """
        ).fetchall()
        for url, name, fmt in urls:
            print(f"\ntry FFS: {name} [{fmt}]")
            if try_get(url, dest if (fmt or "").upper() == "CSV" else RAW / "medi_cal_ffs_providers_bundle.zip"):
                break
            time.sleep(1)

    # SCO series
    sco = [
        ("sco_city_expenditures.csv", "city-expenditures"),
        ("sco_county_expenditures.csv", "county-expenditures"),
        ("sco_special_districts_expenditures.csv", "special-districts-expenditures"),
        ("sco_street_expenditures.csv", "street-expenditures"),
        ("sco_road_expenditures.csv", "road-expenditures"),
    ]
    for fname, dname in sco:
        dest = RAW / fname
        if dest.exists() and dest.stat().st_size > 1000:
            print(f"SKIP {fname}")
            continue
        url = con.execute(
            "SELECT url FROM catalog_resources WHERE dataset_name = ? AND upper(format) = 'CSV' LIMIT 1",
            [dname],
        ).fetchone()[0]
        # alternate Socrata export forms
        alts = [url]
        if "views/" in url:
            view_id = url.split("views/")[1].split("/")[0]
            base = f"https://bythenumbers.sco.ca.gov/api/views/{view_id}/rows.csv?accessType=DOWNLOAD"
            alts.append(base)
        print(f"\n== {fname} ==")
        ok = False
        for attempt, u in enumerate(alts * 2):  # two rounds
            if try_get(u, dest):
                ok = True
                break
            time.sleep(3 + attempt)
        if not ok:
            print(f"  GIVING UP on {fname}")

    con.close()


if __name__ == "__main__":
    main()
