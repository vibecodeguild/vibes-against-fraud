"""Download Grok-claimed datasets that are not already in data/raw/."""
from __future__ import annotations

import sys
import urllib.request
from pathlib import Path

import duckdb

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
DB = ROOT / "db" / "vaf.duckdb"

# local_filename -> (dataset_name filter, resource filter callable or None)
# resource filter: function(resource_name, format) -> bool
TARGETS = [
    {
        "file": "sco_city_expenditures.csv",
        "dataset": "city-expenditures",
        "landing": "https://data.ca.gov/dataset/city-expenditures",
        "pick": lambda name, fmt: fmt.upper() == "CSV",
    },
    {
        "file": "sco_county_expenditures.csv",
        "dataset": "county-expenditures",
        "landing": "https://data.ca.gov/dataset/county-expenditures",
        "pick": lambda name, fmt: fmt.upper() == "CSV",
    },
    {
        "file": "sco_special_districts_expenditures.csv",
        "dataset": "special-districts-expenditures",
        "landing": "https://data.ca.gov/dataset/special-districts-expenditures",
        "pick": lambda name, fmt: fmt.upper() == "CSV",
    },
    {
        "file": "sco_street_expenditures.csv",
        "dataset": "street-expenditures",
        "landing": "https://data.ca.gov/dataset/street-expenditures",
        "pick": lambda name, fmt: fmt.upper() == "CSV",
    },
    {
        "file": "sco_road_expenditures.csv",
        "dataset": "road-expenditures",
        "landing": "https://data.ca.gov/dataset/road-expenditures",
        "pick": lambda name, fmt: fmt.upper() == "CSV",
    },
    {
        "file": "dgs_leases.csv",
        "dataset": "lease",
        "landing": "https://data.ca.gov/dataset/lease",
        "pick": lambda name, fmt: fmt.upper() == "CSV",
    },
    {
        "file": "medi_cal_ffs_providers.csv",
        "dataset": "profile-of-enrolled-medi-cal-fee-for-service-ffs-providers",
        "landing": "https://data.ca.gov/dataset/profile-of-enrolled-medi-cal-fee-for-service-ffs-providers",
        "pick": lambda name, fmt: fmt.upper() == "CSV"
        and "Enrolled Medi-Cal" in (name or ""),
    },
    {
        "file": "ehr_incentive_payments_providers.csv",
        "dataset": "ehr-incentive-program-payments-providers",
        "landing": "https://data.ca.gov/dataset/ehr-incentive-program-payments-providers",
        "pick": lambda name, fmt: fmt.upper() == "CSV" and (name or "") == "CSV",
    },
    {
        "file": "ehr_incentive_payments_hospitals.csv",
        "dataset": "ehr-incentive-program-payments-hospitals",
        "landing": "https://data.ca.gov/dataset/ehr-incentive-program-payments-hospitals",
        "pick": lambda name, fmt: fmt.upper() == "CSV" and (name or "") == "CSV",
    },
]


def download(url: str, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    print(f"  GET {url[:120]}...")
    req = urllib.request.Request(
        url,
        headers={"User-Agent": "vibes-against-fraud/0.1 (research; open-data)"},
    )
    with urllib.request.urlopen(req, timeout=600) as resp, open(dest, "wb") as out:
        total = 0
        while True:
            chunk = resp.read(1024 * 1024)
            if not chunk:
                break
            out.write(chunk)
            total += len(chunk)
    print(f"  wrote {dest.name}: {total:,} bytes")


def main() -> None:
    con = duckdb.connect(str(DB), read_only=True)
    try:
        for t in TARGETS:
            dest = RAW / t["file"]
            if dest.exists() and dest.stat().st_size > 0:
                print(f"SKIP (already on disk): {t['file']}")
                continue
            rows = con.execute(
                "SELECT resource_name, format, url FROM catalog_resources WHERE dataset_name = ?",
                [t["dataset"]],
            ).fetchall()
            matches = [r for r in rows if t["pick"](r[0], r[1] or "")]
            if not matches:
                print(f"FAIL no resource match for {t['dataset']}")
                for r in rows:
                    print(f"   candidates: {r[1]!r} {r[0]!r}")
                continue
            name, fmt, url = matches[0]
            print(f"\n== {t['file']} ({t['dataset']}) ==")
            print(f"  resource: {name} [{fmt}]")
            try:
                download(url, dest)
            except Exception as e:
                print(f"  ERROR: {e}")
                if dest.exists():
                    dest.unlink()
    finally:
        con.close()


if __name__ == "__main__":
    main()
