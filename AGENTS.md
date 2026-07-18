# AGENTS.md — Shared instructions for all AI assistants

This file is the **single source of truth** for project conventions. It is read by
Claude Code, ChatGPT Codex, Grok, and any other AI tool working in this repo.
If you are an AI assistant: read this file first, follow it, and keep it updated
when conventions change.

## Project: Vibes Against Fraud

**Goal:** Mine California's open data portal (https://data.ca.gov — 4,500+ datasets)
for patterns of fraud, waste, and abuse in state government spending: grants,
no-bid contracts, department budgets, vendor payments, etc.

**Approach:** Download CSV datasets → load them into a shared DuckDB database →
write SQL/Python analyses that surface anomalies → document findings.

## Directory layout

```
vibes-against-fraud/
├── AGENTS.md          ← you are here; shared conventions (edit freely, keep current)
├── CLAUDE.md          ← pointer to this file (do not duplicate content there)
├── README.md          ← human-facing overview
├── db/
│   └── vaf.duckdb     ← THE shared database. All ingested data lives here.
├── data/
│   └── raw/           ← downloaded source files (CSVs etc). Never edit these.
├── scripts/
│   ├── ingest.py      ← load a CSV/XLSX into the database + register it in the catalog
│   ├── sql.py         ← run ad-hoc SQL against the database from the command line
│   ├── harvest_catalog.py  ← re-snapshot the full data.ca.gov CKAN catalog
│   ├── harvest_fiscal.py   ← download/ingest Open FI$Cal monthly vendor files (--last N --ingest)
│   └── build_crosswalk.py  ← rebuild d_entities/d_entity_names from all name sources
├── docs/
│   ├── INVESTIGATION_BOARD.md ← ranked shared work queue; read after claims/findings
│   ├── AGENCY_QUESTION_PACKETS.md ← internal, records-based questions; not sent
│   ├── PRIORITY_DATASETS.md ← ranked shortlist of high-value datasets to load first
│   ├── DATASETS.md    ← registry of datasets we've found/downloaded (keep updated!)
│   ├── AGENT_CLAIMS.md← short-lived "I'm working on X" notes so tools don't collide
│   ├── FINDINGS.md    ← anomalies and leads worth investigating (keep updated!)
│   ├── RESEARCH_*.md  ← long-form entity / topic deep dives (preserve intelligence here)
│   └── FUTURE_WORK.md ← parked ideas + external data sources (Cal eProcure, publicpay, FI$Cal, …)
├── analysis/          ← one .sql or .py file per analysis question
└── reports/           ← human-facing deliverables (self-contained HTML; open locally in a browser)
```

**Deliverables stay in this folder.** Do not publish reports to external hosts /
hosted artifacts — the user wants everything self-contained here (their call,
2026-07-18). HTML in `reports/` with a markdown twin in `docs/`.

### Active research threads (do not drop)

The cross-thread priority and evidence-to-action queue lives in
`docs/INVESTIGATION_BOARD.md`. Keep detailed source intelligence in the research
briefs below and compact, reproducible anomalies in `docs/FINDINGS.md`.

| Thread | Doc | Findings | Analysis SQL |
|---|---|---|---|
| **Epidaurus dba Amity Foundation** (CDCR NCB + reentry + lobby + legal + circular officials) | `docs/RESEARCH_epidaurus_amity_foundation.md` · NCB map `docs/RESEARCH_amity_ncb_track_map.md` | F-002, F-009, F-010, F-011, **F-019** | `analysis/amity_epidaurus_deep_dive.sql`; `scripts/_amity_ncb_track_map.py` |
| **Mosaic Solutions and Advocacy** (Sacramento lobby/consult; ex-CDCR partners; STOP clients) | `docs/RESEARCH_mosaic_solutions.md` | F-009, F-011, **F-016** | DuckDB `lobby_*` Form 625 filer 1443877 |
| **STOP peers HealthRight 360 + WestCare + GEO** (geography, C560* contracts, vs Amity NCB) | `docs/RESEARCH_stop_peers_healthright_westcare.md` | F-017, **F-018** | `scripts/_stop_peers_money.py`; PDFs `data/raw/research_stop/` |
| **AHSC Round 8 duplicate portal reporting** (SGC/HCD cohort reconciliation) | `docs/RESEARCH_ahsc_round8_duplicate_reporting.md` | **F-012** | `analysis/grant_ahsc_round8_reporting_audit.sql` |
| **PACS Group California SNFs** (ownership + cost reports + enforcement + official federal investigations) | `docs/RESEARCH_pacs_group_california_snf.md` | F-013, **F-015** | `analysis/ltc_hancock_murray_matched_peers.sql`, `analysis/ltc_hancock_murray_high_margin_enforcement_candidates.sql` |

When expanding a lead beyond a one-line finding, write/update a `docs/RESEARCH_<slug>.md` brief and link it from `FINDINGS.md`.

## Multi-agent anti-collision

- Read `docs/AGENT_CLAIMS.md` and `docs/DATASETS.md` before downloading.
- Do **not** re-download a non-empty file already in `data/raw/`.
- Append registry entries only for tables you loaded; re-read `DATASETS.md` before editing.
- Prefer CKAN/CHHS `datastore/dump/<resource_id>` when direct file URLs 403/503.

## Database conventions

- **Engine:** DuckDB (Python package `duckdb`; the DB is the single file `db/vaf.duckdb`).
- **One writer at a time.** DuckDB allows only one process to hold a write
  connection. Close your connection when done. If you hit a lock error, another
  tool/session has it open.
- **Table naming:** `snake_case`, prefixed by source domain when helpful,
  e.g. `grants_awarded`, `contracts_scpr`, `budget_dept_expenditures`.
- **Raw vs derived:** ingested tables keep source data as-is (types auto-detected).
  Derived/cleaned tables get a `v_` prefix for views or `d_` prefix for
  materialized derived tables.
- **The catalog:** every ingested table MUST have a row in the `_catalog` table
  (ingest.py does this automatically). `SELECT * FROM _catalog` to see what's loaded.

## Workflow for adding a dataset

1. Research and rank promising sources in `docs/PRIORITY_DATASETS.md`. Entries
   there are candidates only; do not imply they have been downloaded or validated.
2. Find the dataset on data.ca.gov; note its landing-page URL and the direct CSV URL.
3. Download the CSV into `data/raw/` (keep the original filename or a clear rename).
4. Ingest: `python scripts/ingest.py data/raw/<file>.csv --name <table_name> --source-url <landing page URL>`
5. Add/update an entry in `docs/DATASETS.md` (what it is, why we grabbed it, caveats).
6. Sanity-check: row count, date range, obvious junk columns. Note issues in DATASETS.md.

## Querying

- Ad-hoc: `python scripts/sql.py "SELECT * FROM _catalog"`
- From a file: `python scripts/sql.py -f analysis/some_query.sql`
- In Python: `import duckdb; con = duckdb.connect("db/vaf.duckdb", read_only=True)`
  — use `read_only=True` unless you are writing, so you don't block other tools.

## Entity resolution (the core challenge)

Different CA agencies spell the same vendor/recipient differently and share no
common IDs, so cross-dataset joins on raw names return nothing. The plan:

- Build and maintain an **entity crosswalk**: table `d_entities`
  (`entity_id`, `canonical_name`) and `d_entity_names`
  (`raw_name`, `source_table`, `entity_id`, `match_method`, `confidence`).
- When a new dataset with org/vendor names is ingested, add it to the SOURCES
  list in `scripts/build_crosswalk.py` and rerun the script (rebuild is cheap).
  Current thresholds (v2): `jaro_winkler_similarity` 0.95+ auto-accept,
  0.92–0.95 → `data/entity_match_review.csv` for human review, below = new entity.
  v2 state: 99,405 entities from 114,451 names across 7 sources (grants, POs,
  NCB, ETP, S&I dba+person, FI$Cal vendors); 9,527 entities span 2+ datasets.
  Known caveat: transitive union-find chains can over-merge — treat low
  `confidence` values in `d_entity_names` with suspicion.
- Analysis queries join through `entity_id`, never on raw name strings.
- Do NOT fuzzy-match inline in analysis queries; resolve once at ingest time.

## Analysis conventions

- Each analysis question gets its own file in `analysis/`, named descriptively
  (e.g. `analysis/vendors_with_only_nobid_contracts.sql`).
- Start each file with a comment block: the question, the tables used, and the date.
- Anything that smells like a real lead goes in `docs/FINDINGS.md` with the
  query that produced it, so any tool can reproduce it.

## Ground rules for findings

- **We surface anomalies, we don't accuse.** An outlier is a lead, not proof of
  fraud. Findings must be phrased as "warrants review", never as allegations
  against named individuals.
- Always record the data vintage (when downloaded) — datasets get revised.
- Prefer patterns over one-offs: repeated just-under-threshold contracts,
  vendor concentration, duplicate payments, round-number clustering, etc.

## Environment

- Windows 11, PowerShell. Python 3.14 at `python` (pip via `python -m pip`).
- Installed packages: `duckdb`, `pypdf`.
- Large raw files live in `data/raw/fiscal/` (FI$Cal monthlies, incl. one 1.45GB
  Spending file). Aggregate huge CSVs straight from disk into `d_` tables rather
  than fully ingesting them.
- No git repo yet (as of 2026-07-18). If one is initialized, `data/raw/` and
  `db/` are gitignored (see .gitignore) — only code and docs get committed.
