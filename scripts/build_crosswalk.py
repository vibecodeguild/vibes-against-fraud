"""Build the entity crosswalk: d_entities + d_entity_names.

Collects distinct organization/vendor names from all name-bearing tables,
normalizes them, merges exact-normalized duplicates, then fuzzy-merges
near-duplicates with jaro_winkler_similarity >= AUTO_ACCEPT within blocking
prefixes. Pairs in [REVIEW_LOW, AUTO_ACCEPT) go to data/entity_match_review.csv
for human review and are NOT merged.

Rerun-safe: rebuilds d_entities / d_entity_names from scratch each run.
Analysis queries join through entity_id per AGENTS.md.

Usage: python scripts/build_crosswalk.py
"""

import csv
import sys
import time
from pathlib import Path

import duckdb

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_ROOT / "db" / "vaf.duckdb"
REVIEW_PATH = PROJECT_ROOT / "data" / "entity_match_review.csv"

AUTO_ACCEPT = 0.95
REVIEW_LOW = 0.92  # v2: raised from 0.88 — the 0.88 floor produced a 261k-pair review file nobody can read
BLOCK_LEN = 4  # names must share this normalized prefix to be compared

# name sources: (source_table label, SQL producing raw_name + uses)
SOURCES = [
    ("grant_awards", "SELECT RecipientName AS raw_name, COUNT(*) AS uses FROM v_grant_awards GROUP BY 1"),
    ("purchase_orders", "SELECT supplier_name AS raw_name, COUNT(*) AS uses FROM v_purchase_orders GROUP BY 1"),
    ("contracts_ncb", "SELECT contractor_or_commodity AS raw_name, COUNT(*) AS uses FROM contracts_ncb GROUP BY 1"),
    ("contracts_etp", "SELECT company_name AS raw_name, COUNT(*) AS uses FROM v_contracts_etp GROUP BY 1"),
    ("si_list_dba", 'SELECT "A/K/A-Also Known As\nD/B/A-Doing Business as" AS raw_name, COUNT(*) AS uses FROM medical_suspended_ineligible GROUP BY 1'),
    ("si_list_person", 'SELECT "First Name" || \' \' || "Last Name" AS raw_name, COUNT(*) AS uses FROM medical_suspended_ineligible GROUP BY 1'),
    ("fiscal_vendors", "SELECT VENDOR_NAME AS raw_name, COUNT(*) AS uses FROM fiscal_vendor_transactions GROUP BY 1"),
    # organizations that employ lobbying firms (CAL-ACCESS client schedules)
    ("lobby_clients", "SELECT CLI_NAML AS raw_name, COUNT(*) AS uses FROM lobby_employers WHERE CLI_NAML IS NOT NULL AND (CLI_NAMF IS NULL OR CLI_NAMF = '') GROUP BY 1"),
]

# normalized names that are placeholders, not entities
BLACKLIST = {
    "various", "na", "n a", "none", "unknown", "multiple", "misc",
    "miscellaneous", "confidential", "redacted", "not applicable", "tbd",
    "various suppliers", "various vendors", "see attached", "other",
    "employee", "state employee", "payee", "vendor", "supplier", "refund",
    "one time vendor", "one time payee", "do not use",
}

NORM_SQL = """
regexp_replace(
    regexp_replace(
        regexp_replace(
            regexp_replace(lower(trim(raw_name)), '&', ' and ', 'g'),
            '[^a-z0-9 ]', ' ', 'g'),
        '\\s+', ' ', 'g'),
    '( (inc|incorporated|llc|l l c|corp|corporation|company|co|ltd|limited|lp|llp|pllc|pc|dba))+$', '', 'g')
"""


def connect_with_retry(attempts: int = 6, wait_s: float = 10.0) -> duckdb.DuckDBPyConnection:
    for i in range(attempts):
        try:
            return duckdb.connect(str(DB_PATH))
        except duckdb.IOException:
            if i == attempts - 1:
                raise
            print(f"db locked by another agent; retrying in {wait_s:.0f}s ({i + 1}/{attempts})")
            time.sleep(wait_s)
    raise RuntimeError("unreachable")


class UnionFind:
    def __init__(self):
        self.parent = {}

    def find(self, x):
        self.parent.setdefault(x, x)
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, a, b):
        ra, rb = self.find(a), self.find(b)
        if ra != rb:
            self.parent[rb] = ra


def main() -> None:
    con = connect_with_retry()
    try:
        union_sql = " UNION ALL ".join(
            f"SELECT '{label}' AS source_table, raw_name, uses FROM ({q})"
            for label, q in SOURCES
        )
        con.execute(f"""
            CREATE OR REPLACE TEMP TABLE _names AS
            SELECT source_table, raw_name, uses, {NORM_SQL} AS norm
            FROM ({union_sql})
            WHERE raw_name IS NOT NULL AND trim(raw_name) <> ''
        """)
        con.execute(f"""
            DELETE FROM _names
            WHERE length(norm) < 3 OR norm IN ({','.join("'" + b + "'" for b in BLACKLIST)})
        """)
        n_names = con.execute("SELECT COUNT(*), COUNT(DISTINCT norm) FROM _names").fetchone()
        print(f"collected {n_names[0]:,} (source, raw_name) pairs -> {n_names[1]:,} distinct normalized names")

        # fuzzy candidate pairs within blocking prefix
        pairs = con.execute(f"""
            WITH norms AS (SELECT DISTINCT norm FROM _names)
            SELECT a.norm, b.norm, jaro_winkler_similarity(a.norm, b.norm) AS sim
            FROM norms a JOIN norms b
              ON left(a.norm, {BLOCK_LEN}) = left(b.norm, {BLOCK_LEN})
             AND a.norm < b.norm
            WHERE jaro_winkler_similarity(a.norm, b.norm) >= {REVIEW_LOW}
        """).fetchall()
        auto = [(a, b, s) for a, b, s in pairs if s >= AUTO_ACCEPT]
        review = [(a, b, s) for a, b, s in pairs if s < AUTO_ACCEPT]
        print(f"fuzzy candidates: {len(auto):,} auto-merge (>= {AUTO_ACCEPT}), {len(review):,} for review")

        uf = UnionFind()
        for a, b, _ in auto:
            uf.union(a, b)

        norms = [r[0] for r in con.execute("SELECT DISTINCT norm FROM _names").fetchall()]
        root_of = {n: uf.find(n) for n in norms}
        con.execute("CREATE OR REPLACE TEMP TABLE _roots (norm VARCHAR, root VARCHAR)")
        con.executemany("INSERT INTO _roots VALUES (?, ?)", list(root_of.items()))

        # entity ids + canonical name = most-used raw variant (ties: longest)
        con.execute("""
            CREATE OR REPLACE TABLE d_entities AS
            WITH grouped AS (
                SELECT r.root, n.raw_name, SUM(n.uses) AS uses
                FROM _names n JOIN _roots r USING (norm)
                GROUP BY r.root, n.raw_name
            ),
            ranked AS (
                SELECT root, raw_name,
                       ROW_NUMBER() OVER (PARTITION BY root ORDER BY uses DESC, length(raw_name) DESC) AS rn
                FROM grouped
            )
            SELECT ROW_NUMBER() OVER (ORDER BY root) AS entity_id,
                   root AS norm_root,
                   raw_name AS canonical_name
            FROM ranked WHERE rn = 1
        """)
        con.execute("""
            CREATE OR REPLACE TABLE d_entity_names AS
            SELECT n.raw_name,
                   n.source_table,
                   e.entity_id,
                   CASE WHEN n.norm = e.norm_root THEN 'exact_norm' ELSE 'fuzzy_jw' END AS match_method,
                   CASE WHEN n.norm = e.norm_root THEN 1.0
                        ELSE jaro_winkler_similarity(n.norm, e.norm_root) END AS confidence,
                   n.uses
            FROM _names n
            JOIN _roots r USING (norm)
            JOIN d_entities e ON e.norm_root = r.root
        """)

        stats = con.execute("""
            SELECT (SELECT COUNT(*) FROM d_entities),
                   (SELECT COUNT(*) FROM d_entity_names),
                   (SELECT COUNT(*) FROM (
                        SELECT entity_id FROM d_entity_names
                        GROUP BY entity_id HAVING COUNT(DISTINCT source_table) > 1))
        """).fetchone()
        print(f"d_entities: {stats[0]:,} entities; d_entity_names: {stats[1]:,} name links")
        print(f"entities appearing in MORE THAN ONE dataset: {stats[2]:,}")

        # review file with example raw names for each side
        if review:
            raw_by_norm = {}
            for raw, norm in con.execute(
                "SELECT raw_name, norm FROM _names QUALIFY ROW_NUMBER() OVER (PARTITION BY norm ORDER BY uses DESC) = 1"
            ).fetchall():
                raw_by_norm[norm] = raw
            with REVIEW_PATH.open("w", newline="", encoding="utf-8") as f:
                w = csv.writer(f)
                w.writerow(["norm_a", "example_raw_a", "norm_b", "example_raw_b", "similarity", "decision(merge/keep)"])
                for a, b, s in sorted(review, key=lambda x: -x[2]):
                    w.writerow([a, raw_by_norm.get(a, ""), b, raw_by_norm.get(b, ""), round(s, 4), ""])
            print(f"wrote {len(review):,} gray-zone pairs to {REVIEW_PATH} for human review")
    finally:
        con.close()


if __name__ == "__main__":
    main()
