"""Load a CSV file into the shared DuckDB database and register it in the catalog.

Usage:
    python scripts/ingest.py data/raw/some_file.csv --name grants_awarded --source-url "https://data.ca.gov/dataset/..."

If --name is omitted, a sanitized version of the filename is used.
Re-ingesting an existing table name replaces the table (the old catalog row is
kept with superseded_at set, so we have ingest history).
"""

import argparse
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

import duckdb

# Windows consoles default to cp1252; force UTF-8 so any Unicode in dataset
# column names or values prints instead of crashing.
sys.stdout.reconfigure(encoding="utf-8", errors="replace")

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_ROOT / "db" / "vaf.duckdb"

CATALOG_DDL = """
CREATE TABLE IF NOT EXISTS _catalog (
    table_name    VARCHAR NOT NULL,
    source_file   VARCHAR,
    source_url    VARCHAR,
    row_count     BIGINT,
    column_count  INTEGER,
    ingested_at   TIMESTAMP NOT NULL,
    superseded_at TIMESTAMP,
    notes         VARCHAR
);
"""


def sanitize_table_name(raw: str) -> str:
    """Turn an arbitrary filename into a safe snake_case table name."""
    name = raw.lower()
    name = re.sub(r"[^a-z0-9]+", "_", name).strip("_")
    if not name or name[0].isdigit():
        name = "t_" + name
    return name


def ingest(
    csv_path: Path,
    table_name: str,
    source_url: str | None,
    notes: str | None,
    force_header: bool = False,
) -> None:
    if not csv_path.exists():
        sys.exit(f"error: file not found: {csv_path}")

    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(DB_PATH))
    try:
        con.execute(CATALOG_DDL)

        now = datetime.now(timezone.utc).replace(tzinfo=None)
        existed = con.execute(
            "SELECT COUNT(*) FROM _catalog WHERE table_name = ? AND superseded_at IS NULL",
            [table_name],
        ).fetchone()[0]
        if existed:
            print(f"note: table '{table_name}' already exists; replacing it.")
            con.execute(
                "UPDATE _catalog SET superseded_at = ? WHERE table_name = ? AND superseded_at IS NULL",
                [now, table_name],
            )

        if csv_path.suffix.lower() in (".xlsx", ".xls"):
            # DuckDB's excel extension (auto-installed on first use)
            con.execute(
                f'CREATE OR REPLACE TABLE "{table_name}" AS '
                "SELECT * FROM read_xlsx(?)",
                [str(csv_path)],
            )
        else:
            # sample_size=-1 scans the whole file for type detection: slower, but
            # avoids mis-typed columns when the first rows aren't representative.
            # Government CSVs are often non-compliant (mixed line endings, stray
            # quotes), so fall back to lenient parsing — but never ignore_errors,
            # which would silently drop rows.
            header_option = ", header=true" if force_header else ""
            try:
                con.execute(
                    f'CREATE OR REPLACE TABLE "{table_name}" AS '
                    f"SELECT * FROM read_csv(?, sample_size=-1{header_option})",
                    [str(csv_path)],
                )
            except duckdb.InvalidInputException:
                print("warning: strict CSV parsing failed; retrying with strict_mode=false. "
                      "Eyeball the loaded data extra carefully.")
                con.execute(
                    f'CREATE OR REPLACE TABLE "{table_name}" AS '
                    f"SELECT * FROM read_csv(?, sample_size=-1, strict_mode=false{header_option})",
                    [str(csv_path)],
                )

        row_count = con.execute(f'SELECT COUNT(*) FROM "{table_name}"').fetchone()[0]
        column_count = len(con.execute(f'DESCRIBE "{table_name}"').fetchall())

        con.execute(
            "INSERT INTO _catalog (table_name, source_file, source_url, row_count, column_count, ingested_at, notes) "
            "VALUES (?, ?, ?, ?, ?, ?, ?)",
            [table_name, str(csv_path.relative_to(PROJECT_ROOT)) if csv_path.is_relative_to(PROJECT_ROOT) else str(csv_path),
             source_url, row_count, column_count, now, notes],
        )

        print(f"loaded '{table_name}': {row_count:,} rows x {column_count} columns")
        print("\ncolumns:")
        for col_name, col_type, *_ in con.execute(f'DESCRIBE "{table_name}"').fetchall():
            print(f"  {col_name}  ({col_type})")
        print("\nRemember to add an entry to docs/DATASETS.md")
    finally:
        con.close()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("csv", type=Path, help="path to the CSV file to load")
    parser.add_argument("--name", help="table name (default: sanitized filename)")
    parser.add_argument("--source-url", help="data.ca.gov landing page URL for provenance")
    parser.add_argument("--notes", help="free-text note stored in the catalog")
    parser.add_argument(
        "--force-header",
        action="store_true",
        help="treat the first CSV row as column names when automatic header detection fails",
    )
    args = parser.parse_args()

    table_name = args.name or sanitize_table_name(args.csv.stem)
    ingest(args.csv, table_name, args.source_url, args.notes, args.force_header)


if __name__ == "__main__":
    main()
