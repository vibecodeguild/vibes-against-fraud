"""Run ad-hoc SQL against the shared database from the command line.

Usage:
    python scripts/sql.py "SELECT * FROM _catalog"
    python scripts/sql.py -f analysis/some_query.sql
    python scripts/sql.py --write "CREATE VIEW v_foo AS ..."

Opens read-only by default so it never blocks other tools; pass --write for DDL/DML.
"""

import argparse
import sys
from pathlib import Path

import duckdb

# Windows consoles default to cp1252, which chokes on DuckDB's box-drawing
# table output. Force UTF-8 so results always print.
sys.stdout.reconfigure(encoding="utf-8", errors="replace")

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_ROOT / "db" / "vaf.duckdb"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("query", nargs="?", help="SQL to run")
    parser.add_argument("-f", "--file", type=Path, help="read SQL from a file instead")
    parser.add_argument("--write", action="store_true", help="open the DB writable (default is read-only)")
    args = parser.parse_args()

    if args.file:
        sql = args.file.read_text(encoding="utf-8")
    elif args.query:
        sql = args.query
    else:
        parser.error("provide SQL as an argument or via -f FILE")

    if not DB_PATH.exists():
        sys.exit(f"error: database not found at {DB_PATH} — ingest a dataset first (scripts/ingest.py)")

    con = duckdb.connect(str(DB_PATH), read_only=not args.write)
    try:
        result = con.sql(sql)
        if result is not None:
            result.show(max_rows=100)
        else:
            print("ok")
    finally:
        con.close()


if __name__ == "__main__":
    main()
