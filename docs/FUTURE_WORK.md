# Future Work — Sidebarred Ideas & External Data Sources

Things we deliberately set aside, documented so any tool (or the human) can
pick them up later. Last updated 2026-07-18.

---

## Sidebar 1: Fish & Wildlife GIS database

**Status:** parked 2026-07-18 (irrelevant to the money-flow work, but interesting).

The single biggest slice of data.ca.gov is the California Department of Fish
and Wildlife: **2,365 datasets (~52% of the whole portal)**. Mostly ArcGIS
GeoServices layers, GeoJSON, KML, and shapefiles:

- Species ranges and predicted habitat (CWHR models, one dataset per species)
- Fisheries Restoration Grant Program project locations **(money + geography!)**
- Watershed Restoration Grant Awards [ds2663] **(money + geography!)**
- Conservation easements, ecological reserves, wildlife areas (state-owned land)
- Marine/bathymetry surveys, vegetation maps

**Why it could matter later:** the grant-funded restoration projects have
locations and dollar amounts. A spatial database (DuckDB has a first-class
`spatial` extension) would let us ask: are grant dollars clustering on
specific parcels/landowners? Do restoration awards overlap the same geography
repeatedly across programs (double-funding)? Who owns land adjacent to
state acquisitions? That's a genuinely novel fraud/waste lens.

**How to resume:** all 2,365 datasets are already in our `catalog_datasets`
table (`WHERE org_title = 'California Department of Fish and Wildlife'`), with
resource URLs in `catalog_resources`. Install the DuckDB spatial extension
(`INSTALL spatial; LOAD spatial;`) and ingest GeoJSON directly.

---

## Sidebar 2: External data sources NOT on data.ca.gov

The portal has major gaps. The highest-value money data lives on separate
state sites, most with bulk downloads. These are the join partners that turn
isolated datasets into a connected graph.

### 2a. Cal eProcure / SCPRS — current state contracts (post-2015)
- **URL:** https://caleprocure.ca.gov
- **What:** the State Contract & Procurement Registration System — the live
  successor to our 2012-2015 Purchase Order dataset. Contract awards, vendors,
  amounts, acquisition type (competitive vs not), certifications (SB/DVBE).
- **Access:** searchable UI; bulk export needs investigation. DGS also posts
  consolidated purchasing reports. If no bulk file exists, this may need a
  scripted scrape or a Public Records Act request.
- **Why it matters:** extends split-purchase/no-bid pattern detection to the present day.

### 2b. publicpay.ca.gov — every public employee's compensation
- **URL:** https://publicpay.ca.gov (State Controller's Office)
- **What:** position-level wages + benefits for state, city, county, special
  district, CSU/UC employees. ~2009 → present.
- **Access:** confirmed bulk CSV downloads (per year, per entity type) under
  the site's "Raw Export" / download section.
- **Why it matters:** the City of Bell playbook — salary outliers vs peer
  entities; also cross-checks: officials at entities that award contracts to
  related parties.

### 2c. Open FI$Cal — state expenditure detail ✅ VALIDATED & HARVESTING (2026-07-18)
- **URL:** https://open.fiscal.ca.gov
- **What:** the state's accounting system made public — vendor-level payment
  transactions by department, fund, program.
- **Access — SOLVED:** manifest CSV at
  `https://adwoutputfilesadlsstore.blob.core.windows.net/transparency/MonthlyVendorTransactionPointer/MonthlyVendorTransactionPointer.csv`
  lists 119 monthly files (~100-130MB each, ~14GB total), current through
  April 2026 (FY25P10). Ignore the site's stale "no data after May 2021" banner.
  Use `scripts/harvest_fiscal.py --last N --ingest` → appends into
  `fiscal_vendor_transactions` (deduped by source_file). One month ≈ 315k
  transactions / $4.8B / ~15k vendors.
- **Why it matters:** THE spine of state-side spending. Vendor names here join
  to grants, contracts, and the exclusion list via our entity crosswalk.
- **Remaining:** backfill beyond the last 12 months (bulk ~14GB run); also
  "Monthly Spending Transaction Files" (no vendor name, but complete) and
  per-department variants exist on the same blob store.

### 2d. Cal-Access — lobbying & campaign finance
- **URL:** https://www.sos.ca.gov/campaign-lobbying/cal-access-resources (bulk: CAL-ACCESS raw data export)
- **What:** who pays which lobbying firms to influence which agencies; campaign
  contributions to state officials.
- **Access:** nightly full bulk export (ZIP of TSVs) — well documented by
  journalism projects (e.g. california-civic-data-coalition).
- **Why it matters:** the connection layer — vendors winning no-bid contracts
  who also lobby/donate. Correlation ≠ corruption, but it ranks leads.

### 2e. SOS bizfile — business entity registrations
- **URL:** https://bizfileonline.sos.ca.gov
- **What:** corporate/LLC registrations: officers, agents, addresses, filing dates.
- **Access:** free search UI; bulk data is a paid product. API options need investigation.
- **Why it matters:** pierces shell companies — same officer/address behind
  multiple "different" vendors; entities incorporated days before winning awards.

### 2f. USAspending.gov + SAM.gov exclusions — the federal layer
- **URL:** https://www.usaspending.gov/download_center ; https://sam.gov/exclusions
- **What:** all federal awards flowing to CA entities; the federal
  debarment/exclusion list (complement to Medi-Cal S&I).
- **Access:** excellent bulk downloads + APIs, both free.
- **Why it matters:** entities excluded federally but still paid by CA (or vice
  versa); double-dipping state + federal grants for the same work.

### Suggested priority when we return
1. **Open FI$Cal** (2c) — biggest bang, clean bulk files
2. **publicpay.ca.gov** (2b) — Bell-playbook outlier detection
3. **Cal-Access** (2d) — connection layer
4. **Cal eProcure** (2a) — needs access investigation first
5. SAM.gov exclusions (2f) — small file, quick win alongside S&I list
6. SOS bizfile (2e) — as needed to chase specific entities

---

## Active entity chase: Epidaurus dba Amity Foundation

**Do not park this cold.** Full intelligence:
`docs/RESEARCH_epidaurus_amity_foundation.md` · `docs/RESEARCH_mosaic_solutions.md` ·
Findings **F-002**, **F-009**, **F-011**, **F-016** · `analysis/amity_epidaurus_deep_dive.sql`

### Open actions (any agent)

| # | Action | Why |
|---|---|---|
| 1 | Cal-Access / Power Search bulk: Bond, Mullen, Arbiter, Rettmer, Crawford, Mellizo, Garcia, Jacinto, Sainz, Manning, Urbina, Stokes + employers Amity/Epidaurus | Personal & org campaign donations |
| 2 | Multi-year lobby Form 625 for Amity employer + Mosaic Solutions payments (2021–2026) | Full spend beyond CalMatters 2021–22 snapshot |
| 3 | Cal eProcure / PRA: NCB20243036 / 037 / 038 full CDCR contracts | Unit rates, sole-source justification, SOW |
| 4 | ~~Open FI$Cal vendor payments to Epidaurus/Amity~~ **DONE (Claude 2026-07-18)** — only $4.3M named payments in 12mo (BSCC/CWIB/DIR); CDCR is structurally ABSENT from vendor files (see F-010), so cash-paid vs authorized needs the no-vendor Spending files or PRA (action #3) | Cash paid vs authorized |
| 5 | Full 990 PDF FY23–25 + Schedule L | Related-party / real estate / “other” comp |
| 6 | County assessor: 3801 S Broadway LA, 3745 S Grand LA, Vista Ranch APN | Own vs lease; market-rate tests |
| 7 | Digital Democracy: budget items Kernan/Souza advocated (Item 7, issue 109, etc.) | What they asked the Legislature for |
| 8 | Entity-resolve grant name typos (`Epidaraus`) | Avoid split totals |
| 9 | ~~Pull Atkins disposition~~ **DONE** — PAGA $850k approved 2025-05-22 | See research §7.1.A |
| 10 | ~~PREA audit~~ **DONE** — 41/0 clean; PDF archived | `data/raw/research_amity/` |
| 11 | ~~LCO penalty~~ **DONE** — $27,398 on 2024-09-03 | Violation Tracker |
| 12 | Pull remaining complaints: Hernandez, Davis 26STCV13079, Quintana CVRI2401136, Andino, Agustin; Clear & Convincing | Odyssey / attorney request — paywalled |
| 13 | ~~CourtListener RECAP search~~ **DONE** (noisy; no federal fraud lead) | `data/raw/research_amity/courtlistener_hits.json` |
| 14 | ~~DHCS active SUD licenses~~ **DONE** (4 Epidaurus + 1 Amity SD LLC) | `dhcs_amity_licenses_snapshot.csv` |
| 15 | DIR portal interactive lookup for $27,398 LCO case (Labor Code sections, worksite) | cadir.my.site.com — needs browser session |
| 16 | DHCS **suspended/revoked** SUD programs list vs Epidaurus app numbers | Active layer has no discipline flag |
| 17 | Confirm **Amity San Diego LLC** ownership vs Epidaurus (SOS bizfile) | Separate legal entity in GIS |
| 18 | **Barry Lindstrom** bankruptcy 6:23-bk-15604 — skim for Amity-related debts | Former residential leader |
| 19 | Map **Amity Project * Street LLC** entities (SOS bizfile + LAHD packages) | GP seats in public housing deals (F-011) |
| 20 | CA **revolving-door / cooling-off** rules vs Cate, Darby Kernan, Kathy Prizmich Kernan timelines | Compliance check only |
| 21 | Full Form 625 issue codes: which bills/budget items Mosaic filed for Amity | Close the “what did they ask for” gap |
| 22 | **Mosaic firm deep-dive open items** — SOS LLC members; Cate/Prizmich registration status; confirm Amity 990 ~$315k contractor line; Souza structure | F-016 (**Form 625 multi-year DONE** in DuckDB) |
| 23 | PRA / eProcure: full **Exhibit B** totals for C5608107/04/7753 + any **post-2025 STOP recompete** (C561*) | F-017/F-018 — SOWs archived; budget pages partial |
| 24 | Unit-rate / bed-day compare Amity vs HealthRight vs WestCare vs GEO from Exhibit B rate tables | Peer pricing |
| 25 | Map Amity **NCB ~$305M tracks** → STOP PA5 vs CCTRP / MCRP / FCRP | **Partial (F-019)** — structure done; need SOW labels for NCB20243036/37/38 |
| 27 | PRA: **NCB20222533/536/537** (Apr 2023 origins) + **20243036/37/38** tips | Name each track’s program |
| 26 | Scrape CDCR DRP / FI$Cal spending files for payee strings by PA prime (if available) | Cash paid vs authorized |
