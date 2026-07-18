"""Download FFS providers + street/road via working endpoints."""
from __future__ import annotations

import json
import sys
import urllib.request
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
RAW = Path(__file__).resolve().parent.parent / "data" / "raw"

BROWSER = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
    ),
    "Accept": "*/*",
}


def download(url: str, dest: Path) -> bool:
    print(f"GET {url[:140]}")
    try:
        req = urllib.request.Request(url, headers=BROWSER)
        with urllib.request.urlopen(req, timeout=900) as resp:
            total = 0
            with open(dest, "wb") as out:
                while True:
                    chunk = resp.read(1024 * 1024)
                    if not chunk:
                        break
                    out.write(chunk)
                    total += len(chunk)
        # sanity
        head = dest.read_bytes()[:200]
        if b"<!DOCTYPE" in head or b"<html" in head.lower():
            print(f"  FAIL HTML body, removing")
            dest.unlink()
            return False
        print(f"  OK {total:,} bytes -> {dest.name}")
        return True
    except Exception as e:
        print(f"  FAIL {e}")
        if dest.exists() and dest.stat().st_size < 5000:
            dest.unlink(missing_ok=True)
        return False


def main() -> None:
    jobs = [
        (
            "medi_cal_ffs_providers.csv",
            "https://data.chhs.ca.gov/dataset/514c5381-f3dc-4c4a-a9de-a4df9405f046/resource/d652b210-ec3d-4a92-b7e0-e55c3dcbc7dc/download/medi-cal-ffs-provider-listing_07_14_26_v2.csv",
        ),
        # CKAN datastore dumps (hosted on data.ca.gov, not bythenumbers)
        # resource ids from earlier scout / package pages
        (
            "sco_street_expenditures.csv",
            None,  # filled via API below
        ),
    ]

    # resolve street/road resource IDs via CKAN package_show (no local DB needed)
    for slug, fname in [
        ("street-expenditures", "sco_street_expenditures.csv"),
        ("road-expenditures", "sco_road_expenditures.csv"),
    ]:
        dest = RAW / fname
        if dest.exists() and dest.stat().st_size > 10000:
            print(f"SKIP {fname}")
            continue
        api = f"https://data.ca.gov/api/3/action/package_show?id={slug}"
        print(f"\npackage_show {slug}")
        try:
            with urllib.request.urlopen(urllib.request.Request(api, headers=BROWSER), timeout=60) as r:
                pkg = json.load(r)["result"]
        except Exception as e:
            print(f"  package_show fail: {e}")
            continue
        rid = None
        for res in pkg.get("resources", []):
            if (res.get("format") or "").upper() == "CSV" and res.get("datastore_active"):
                rid = res["id"]
                break
        if not rid:
            # any CSV
            for res in pkg.get("resources", []):
                if (res.get("format") or "").upper() == "CSV":
                    # try direct url first
                    if download(res["url"], dest):
                        rid = None
                        break
            if dest.exists() and dest.stat().st_size > 10000:
                continue
            print("  no CSV resource")
            continue
        dump = f"https://data.ca.gov/datastore/dump/{rid}"
        download(dump, dest)

    # FFS
    dest = RAW / "medi_cal_ffs_providers.csv"
    if not dest.exists() or dest.stat().st_size < 10000:
        download(jobs[0][1], dest)
    else:
        print(f"SKIP {dest.name}")

    # marketing purchases (small, unclaimed)
    dest = RAW / "marketing_outreach_2022.csv"
    if not dest.exists():
        # get from package
        api = "https://data.ca.gov/api/3/action/package_show?id=marketing-and-outreach-advertising-materials-purchase-report"
        try:
            with urllib.request.urlopen(urllib.request.Request(api, headers=BROWSER), timeout=60) as r:
                pkg = json.load(r)["result"]
            for res in pkg.get("resources", []):
                name = res.get("name") or ""
                if "2022" in name and (res.get("format") or "").upper() == "CSV":
                    download(res["url"], dest)
                    break
        except Exception as e:
            print(f"marketing fail: {e}")


if __name__ == "__main__":
    main()
