"""Harvest Open FI$Cal monthly vendor-transaction files.

Reads the official manifest (pointer CSV), downloads months not yet present in
data/raw/fiscal/, and (with --ingest) loads each into the combined table
`fiscal_vendor_transactions` with a source_file column, skipping files already
loaded. ~100-130MB per month, 119 months available as of 2026-07-18 (~14GB all).

Usage:
    python scripts/harvest_fiscal.py --list           # show manifest
    python scripts/harvest_fiscal.py --last 12        # download 12 newest months
    python scripts/harvest_fiscal.py --last 12 --ingest
    python scripts/harvest_fiscal.py --all --ingest   # everything (long!)
"""

import argparse
import csv
import io
import sys
import time
import urllib.request
from pathlib import Path

import duckdb

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

PROJECT_ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = PROJECT_ROOT / "data" / "raw" / "fiscal"
DB_PATH = PROJECT_ROOT / "db" / "vaf.duckdb"
POINTER_URL = ("https://adwoutputfilesadlsstore.blob.core.windows.net/"
               "transparency/MonthlyVendorTransactionPointer/MonthlyVendorTransactionPointer.csv")


def fetch_manifest() -> list[dict]:
    req = urllib.request.Request(POINTER_URL, headers={"User-Agent": "vibes-against-fraud harvester"})
    with urllib.request.urlopen(req, timeout=120) as resp:
        text = resp.read().decode("utf-8-sig")
    rows = list(csv.DictReader(io.StringIO(text)))
    # newest first in source; keep that order
    return rows


def download(url: str, dest: Path) -> None:
    req = urllib.request.Request(url, headers={"User-Agent": "vibes-against-fraud harvester"})
    with urllib.request.urlopen(req, timeout=600) as resp, dest.open("wb") as f:
        while chunk := resp.read(1 << 20):
            f.write(chunk)


def ingest_file(con: duckdb.DuckDBPyConnection, path: Path) -> int:
    con.execute("""
        CREATE TABLE IF NOT EXISTS fiscal_vendor_transactions AS
        SELECT *, ''::VARCHAR AS source_file
        FROM read_csv(?, sample_size=-1) LIMIT 0
    """, [str(path)])
    already = con.execute(
        "SELECT COUNT(*) FROM fiscal_vendor_transactions WHERE source_file = ?", [path.name]
    ).fetchone()[0]
    if already:
        print(f"  {path.name}: already loaded ({already:,} rows), skipping")
        return 0
    con.execute(
        "INSERT INTO fiscal_vendor_transactions "
        "SELECT *, ? AS source_file FROM read_csv(?, sample_size=-1)",
        [path.name, str(path)],
    )
    n = con.execute(
        "SELECT COUNT(*) FROM fiscal_vendor_transactions WHERE source_file = ?", [path.name]
    ).fetchone()[0]
    print(f"  {path.name}: loaded {n:,} rows")
    return n


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--list", action="store_true", help="print the manifest and exit")
    group.add_argument("--last", type=int, help="download the N most recent months")
    group.add_argument("--all", action="store_true", help="download every month")
    parser.add_argument("--ingest", action="store_true",
                        help="also append into fiscal_vendor_transactions (deduped by source_file)")
    args = parser.parse_args()

    manifest = fetch_manifest()
    print(f"manifest: {len(manifest)} monthly files, newest = {manifest[0]['FileName']} ({manifest[0]['FileSize']})")
    if args.list:
        for r in manifest:
            print(f"  {r['FileName']:<24} {r['FileSize']:>8}  uploaded {r['UploadDate']}")
        return

    todo = manifest if args.all else manifest[: args.last]
    RAW_DIR.mkdir(parents=True, exist_ok=True)

    downloaded = []
    for r in todo:
        dest = RAW_DIR / r["FileName"]
        if dest.exists() and dest.stat().st_size > 1_000_000:
            print(f"{r['FileName']}: already on disk, skipping download")
        else:
            print(f"{r['FileName']}: downloading ({r['FileSize']})...")
            download(r["Download"], dest)
            time.sleep(0.5)
        downloaded.append(dest)

    if args.ingest:
        con = duckdb.connect(str(DB_PATH))
        try:
            total = sum(ingest_file(con, p) for p in downloaded)
            print(f"ingest complete: {total:,} new rows in fiscal_vendor_transactions")
            print("Remember to update docs/DATASETS.md")
        finally:
            con.close()


if __name__ == "__main__":
    main()
