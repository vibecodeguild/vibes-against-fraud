"""Download the full data.ca.gov dataset catalog via the CKAN API.

Saves raw JSON pages to data/raw/catalog/ and flattens the useful fields into
two CSVs (datasets + resources) ready for ingest into the database.

Usage:
    python scripts/harvest_catalog.py
"""

import csv
import json
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = PROJECT_ROOT / "data" / "raw" / "catalog"
API = "https://data.ca.gov/api/3/action/package_search"
PAGE_SIZE = 500  # CKAN caps rows per request; 500 is safely under typical limits


def fetch_page(start: int) -> dict:
    params = urllib.parse.urlencode({"rows": PAGE_SIZE, "start": start})
    req = urllib.request.Request(f"{API}?{params}", headers={"User-Agent": "vibes-against-fraud catalog survey"})
    with urllib.request.urlopen(req, timeout=120) as resp:
        return json.loads(resp.read().decode("utf-8"))


def main() -> None:
    RAW_DIR.mkdir(parents=True, exist_ok=True)

    datasets, resources = [], []
    start, total = 0, None
    while total is None or start < total:
        data = fetch_page(start)
        if not data.get("success"):
            sys.exit(f"API error at start={start}: {data}")
        result = data["result"]
        total = result["count"]
        page = result["results"]
        (RAW_DIR / f"page_{start:05d}.json").write_text(json.dumps(data), encoding="utf-8")

        for pkg in page:
            org = pkg.get("organization") or {}
            groups = ";".join(g.get("title", "") for g in pkg.get("groups", []))
            tags = ";".join(t.get("name", "") for t in pkg.get("tags", []))
            formats = ";".join(sorted({(r.get("format") or "").upper() for r in pkg.get("resources", []) if r.get("format")}))
            datasets.append({
                "dataset_id": pkg.get("id"),
                "name": pkg.get("name"),
                "title": pkg.get("title"),
                "org_name": org.get("name"),
                "org_title": org.get("title"),
                "groups": groups,
                "tags": tags,
                "formats": formats,
                "num_resources": pkg.get("num_resources"),
                "metadata_created": pkg.get("metadata_created"),
                "metadata_modified": pkg.get("metadata_modified"),
                "notes": (pkg.get("notes") or "").replace("\r", " ").replace("\n", " "),
                "landing_url": f"https://data.ca.gov/dataset/{pkg.get('name')}",
            })
            for r in pkg.get("resources", []):
                resources.append({
                    "dataset_id": pkg.get("id"),
                    "dataset_name": pkg.get("name"),
                    "resource_id": r.get("id"),
                    "resource_name": r.get("name"),
                    "format": (r.get("format") or "").upper(),
                    "url": r.get("url"),
                    "size": r.get("size"),
                    "created": r.get("created"),
                    "last_modified": r.get("last_modified"),
                })

        print(f"fetched {start + len(page)} / {total}")
        start += PAGE_SIZE
        time.sleep(0.5)  # be polite to the portal

    for filename, rows, fieldnames in [
        ("ca_catalog_datasets.csv", datasets, list(datasets[0].keys())),
        ("ca_catalog_resources.csv", resources, list(resources[0].keys())),
    ]:
        out = PROJECT_ROOT / "data" / "raw" / filename
        with out.open("w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, fieldnames=fieldnames)
            w.writeheader()
            w.writerows(rows)
        print(f"wrote {out} ({len(rows)} rows)")


if __name__ == "__main__":
    main()
