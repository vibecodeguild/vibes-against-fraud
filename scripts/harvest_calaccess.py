"""Extract + ingest the lobbying layer from the CAL-ACCESS raw export.

The Secretary of State's nightly dbwebexport.zip (~1.5GB) contains ~75 TSV
tables. This script extracts and ingests the lobbying-relevant subset:

    CVR_REGISTRATION_CD -> lobby_registrations   (who registered to lobby whom)
    LEMP_CD             -> lobby_employers       (firm <-> employer/client links)
    LPAY_CD             -> lobby_payments        (employer $ -> lobbying firm, per quarter)
    LEXP_CD             -> lobby_expenses        (activity expenses)
    LCCM_CD             -> lobby_campaign_contribs (campaign $ reported on lobby filings)
    FILERNAME_CD        -> calaccess_filer_names (filer_id -> every name on record)

Campaign-side tables (RCPT_CD receipts etc., multi-GB) are deliberately NOT
loaded yet — noted in FUTURE_WORK.

Usage: python scripts/harvest_calaccess.py [--zip PATH]
"""

import argparse
import sys
import zipfile
from datetime import datetime, timezone
from pathlib import Path

import duckdb

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_ROOT / "db" / "vaf.duckdb"
DEFAULT_ZIP = PROJECT_ROOT / "data" / "raw" / "calaccess" / "dbwebexport.zip"
EXTRACT_DIR = PROJECT_ROOT / "data" / "raw" / "calaccess" / "extracted"

WANTED = {
    "CVR_REGISTRATION_CD.TSV": "lobby_registrations",
    "LEMP_CD.TSV": "lobby_employers",
    "LPAY_CD.TSV": "lobby_payments",
    "LEXP_CD.TSV": "lobby_expenses",
    "LCCM_CD.TSV": "lobby_campaign_contribs",
    "FILERNAME_CD.TSV": "calaccess_filer_names",
    "FILER_FILINGS_CD.TSV": "calaccess_filer_filings",
    "CVR_LOBBY_DISCLOSURE_CD.TSV": "lobby_disclosure_covers",
    # campaign side (large!): itemized contributions received by campaign committees
    "RCPT_CD.TSV": "campaign_receipts",
}

# tables already loaded this run get skipped unless --force
SKIP_IF_PRESENT = True


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--zip", type=Path, default=DEFAULT_ZIP)
    args = parser.parse_args()

    EXTRACT_DIR.mkdir(parents=True, exist_ok=True)
    zf = zipfile.ZipFile(args.zip)
    by_base = {Path(n).name.upper(): n for n in zf.namelist()}

    con = duckdb.connect(str(DB_PATH))
    try:
        now = datetime.now(timezone.utc).replace(tzinfo=None)
        for base, table in WANTED.items():
            member = by_base.get(base)
            if not member:
                print(f"!! {base} not found in zip — skipping")
                continue
            if SKIP_IF_PRESENT and con.execute(
                "SELECT COUNT(*) FROM duckdb_tables() WHERE table_name = ?", [table]
            ).fetchone()[0]:
                print(f"{table}: already loaded, skipping")
                continue
            dest = EXTRACT_DIR / base
            if not dest.exists() or dest.stat().st_size == 0:
                print(f"extracting {base} ...")
                with zf.open(member) as src, dest.open("wb") as out:
                    while chunk := src.read(1 << 20):
                        out.write(chunk)
            # CAL-ACCESS TSVs: tab-separated, cp1252-ish, occasionally ragged.
            # latin-1 never fails to decode; null_padding handles short rows.
            con.execute(f"""
                CREATE OR REPLACE TABLE {table} AS
                SELECT * FROM read_csv('{dest.as_posix()}',
                    delim='\t', header=true, sample_size=-1,
                    encoding='latin-1', strict_mode=false, null_padding=true,
                    quote='', escape='')
            """)
            n, c = con.execute(
                f"SELECT COUNT(*), (SELECT COUNT(*) FROM pragma_table_info('{table}')) FROM {table}"
            ).fetchone()
            con.execute(
                "UPDATE _catalog SET superseded_at = ? WHERE table_name = ? AND superseded_at IS NULL",
                [now, table],
            )
            con.execute(
                "INSERT INTO _catalog VALUES (?, ?, ?, ?, ?, ?, NULL, ?)",
                [table, f"data/raw/calaccess/extracted/{base}", "https://campaignfinance.cdn.sos.ca.gov/dbwebexport.zip",
                 n, c, now, "CAL-ACCESS nightly raw export, lobbying layer"],
            )
            print(f"loaded {table}: {n:,} rows x {c} cols")
    finally:
        con.close()
    print("\nRemember to update docs/DATASETS.md")


if __name__ == "__main__":
    main()
