"""Retry SCO + FFS without opening DuckDB (hardcoded catalog URLs)."""
from __future__ import annotations

import sys
import time
import urllib.request
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
RAW = Path(__file__).resolve().parent.parent / "data" / "raw"

BROWSER = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
    ),
    "Accept": "text/csv,application/zip,application/octet-stream,*/*",
    "Referer": "https://data.ca.gov/",
}

JOBS = [
    (
        "medi_cal_ffs_providers.csv",
        [
            "https://data.chhs.ca.gov/dataset/514c5381-f3dc-4c4a-a9de-a4df9405f046/resource/d652b210-ec3d-4a92-b7e0-e55c3dcbc7dc/download/medi-cal-ffs-providers.csv",
            "https://data.chhs.ca.gov/dataset/514c5381-f3dc-4c4a-a9de-a4df9405f046/resource/d652b210-ec3d-4a92-b7e0-e55c3dcbc7dc/download",
        ],
    ),
    (
        "sco_city_expenditures.csv",
        [
            "https://bythenumbers.sco.ca.gov/api/views/ju3w-4gxp/rows.csv?accessType=DOWNLOAD",
            "https://bythenumbers.sco.ca.gov/api/v3/views/ju3w-4gxp/export.csv?accessType=DOWNLOAD",
        ],
    ),
    (
        "sco_county_expenditures.csv",
        [
            "https://bythenumbers.sco.ca.gov/api/views/uctr-c2j8/rows.csv?accessType=DOWNLOAD",
            "https://bythenumbers.sco.ca.gov/api/v3/views/uctr-c2j8/export.csv?accessType=DOWNLOAD",
        ],
    ),
    (
        "sco_special_districts_expenditures.csv",
        [
            "https://bythenumbers.sco.ca.gov/api/views/m9u3-wdam/rows.csv?accessType=DOWNLOAD",
            "https://bythenumbers.sco.ca.gov/api/v3/views/m9u3-wdam/export.csv?accessType=DOWNLOAD",
        ],
    ),
    (
        "sco_street_expenditures.csv",
        [
            "https://bythenumbers.sco.ca.gov/api/views/kpck-fpqv/rows.csv?accessType=DOWNLOAD",
            "https://bythenumbers.sco.ca.gov/api/v3/views/kpck-fpqv/export.csv?accessType=DOWNLOAD",
        ],
    ),
    (
        "sco_road_expenditures.csv",
        [
            "https://bythenumbers.sco.ca.gov/api/views/4mhm-c4s8/rows.csv?accessType=DOWNLOAD",
            "https://bythenumbers.sco.ca.gov/api/v3/views/4mhm-c4s8/export.csv?accessType=DOWNLOAD",
        ],
    ),
]


def try_get(url: str, dest: Path) -> bool:
    print(f"  GET {url[:120]}")
    try:
        req = urllib.request.Request(url, headers=BROWSER)
        with urllib.request.urlopen(req, timeout=600) as resp:
            data = resp.read()
        if len(data) < 500:
            print(f"  FAIL tiny body {len(data)}: {data[:200]!r}")
            return False
        # HTML error pages
        head = data[:200].lstrip().lower()
        if head.startswith(b"<!doctype") or head.startswith(b"<html"):
            print(f"  FAIL HTML response")
            return False
        dest.write_bytes(data)
        print(f"  OK {len(data):,} bytes -> {dest.name}")
        return True
    except Exception as e:
        print(f"  FAIL {e}")
        return False


def main() -> None:
    for fname, urls in JOBS:
        dest = RAW / fname
        if dest.exists() and dest.stat().st_size > 1000:
            print(f"SKIP {fname} ({dest.stat().st_size:,} bytes)")
            continue
        print(f"\n== {fname} ==")
        ok = False
        for i, url in enumerate(urls):
            if try_get(url, dest):
                ok = True
                break
            time.sleep(2 + i)
        if not ok:
            print(f"  GIVING UP: {fname}")


if __name__ == "__main__":
    main()
