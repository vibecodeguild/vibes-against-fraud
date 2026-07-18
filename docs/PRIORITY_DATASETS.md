# Dataset Candidates — Survey of data.ca.gov (2026-07-18)

Survey method: harvested all **4,517 dataset** records (30,181 files) via the CKAN
API into `catalog_datasets` / `catalog_resources` tables in `db/vaf.duckdb`,
then queried titles/descriptions/tags for money-flow keywords. Raw JSON snapshot
in `data/raw/catalog/`. Reproduce with `scripts/harvest_catalog.py` and
`analysis/catalog_survey_money_datasets.sql`.

**Portal composition:** ~52% of the portal is Fish & Wildlife GIS/species data
(irrelevant). The money data clusters in: State Controller's Office (170),
Dept of Health Care Services (198), General Services (24), State Library
(grants portal), HCAI (129), Franchise Tax Board (139).

**~1,232 datasets are money-related.** The shortlist below is the curated
starting set, organized as five investigation themes.

---

## Theme A — State grant awards (who receives money)

| # | Dataset | Why |
|---|---------|-----|
| A1 | [Grants Portal Grant Awards 2022-2023](https://data.ca.gov/dataset/california-grants-portal-grant-awards-2022-2023) | Statewide grant awards w/ recipient names + amounts. CSV. |
| A2 | [Grants Portal Grant Awards 2023-2024](https://data.ca.gov/dataset/california-grants-portal-grant-awards-2023-2024) | Same, next FY. Updated daily. |
| A3 | [Grants Portal Grant Awards 2024-2025](https://data.ca.gov/dataset/california-grants-portal-grant-awards-2024-2025) | Same, current FY. Updated daily. |
| A4 | [Grants Portal — Grants Offered](https://data.ca.gov/dataset/california-grants-portal) | All grant opportunities offered; join to awards to see competition levels. |

**Fraud angles:** recipients winning across many unrelated programs; awards to
entities that also appear on the Medi-Cal exclusion list (C1); round-number
clustering; same address/name-variant recipients (entity resolution).

## Theme B — State procurement & contracts (who sells to the state)

| # | Dataset | Why |
|---|---------|-----|
| B1 | [DGS-Approved Non-Competitive Bids](https://data.ca.gov/dataset/dgs-approved-non-competitive-bids) | **The no-bid contracts list.** Current (updated 2026-07). XLSX. |
| B2 | [Purchase Order Data](https://data.ca.gov/dataset/purchase-order-data) | SCPRS purchase orders 2012-2015 w/ vendor, amount, acquisition method. Old but huge; ideal for pattern-detection methods (split purchases, threshold gaming). |
| B3 | [ETP COVID-19 Contracts](https://data.ca.gov/dataset/etp-covid-19-contracts) | COVID-era employment-training contracts (3 CSVs). Emergency spending = elevated fraud risk. |

**Fraud angles:** repeated POs just under competitive-bid thresholds ($10k/$50k/$100k);
vendors that only ever win non-competitive awards; department-level NCB frequency;
COVID emergency spending anomalies.

## Theme C — Medi-Cal (the biggest budget in the state)

| # | Dataset | Why |
|---|---------|-----|
| C1 | [Provider Suspended & Ineligible List](https://data.ca.gov/dataset/provider-suspended-and-ineligible-list-si-list) | **The state's own fraud-exclusion list.** Cross-reference against every other dataset. Updated daily. |
| C2 | [EHR Incentive Payments — Providers](https://data.ca.gov/dataset/ehr-incentive-program-payments-providers) | Named providers + payment amounts. |
| C3 | [EHR Incentive Payments — Hospitals](https://data.ca.gov/dataset/ehr-incentive-program-payments-hospitals) | Named hospitals + payment amounts. |
| C4 | [Profile of Enrolled Medi-Cal FFS Providers](https://data.ca.gov/dataset/profile-of-enrolled-medi-cal-fee-for-service-ffs-providers) | Provider roster with NPI — **the join key** for the health-care graph. |
| C5 | [Medi-Cal Managed Care Capitation Rates](https://data.ca.gov/dataset/medi-cal-managed-care-capitation-rates-by-managed-care-plan-models) | **Loaded 2026-07-18.** Per-plan rates; baseline for spending analysis. |
| C6 | [FQHC Wrap Payment & Managed Care Encounter](https://data.ca.gov/dataset/federally-qualified-health-center-wrap-payment-and-managed-care-encounter) | **Loaded 2026-07-18.** NPI-keyed wrap-record vs encounter matching; persistent reconciliation gaps and facility-level outliers. |

**Fraud angles:** payments to providers on/near the exclusion list (timing!);
excluded providers reappearing under new entity names (entity resolution);
payment-per-encounter outliers.

## Theme D — Local government finance (SCO "By the Numbers")

| # | Dataset | Why |
|---|---------|-----|
| D1 | [City — Expenditures](https://data.ca.gov/dataset/city-expenditures) / [Revenues](https://data.ca.gov/dataset/city-revenues) | Every CA city, standardized categories, FY2003→present. |
| D2 | [County — Expenditures](https://data.ca.gov/dataset/county-expenditures) / [Revenues](https://data.ca.gov/dataset/county-revenues) | Same for all 58 counties. |
| D3 | [Special Districts — Expenditures](https://data.ca.gov/dataset/special-districts-expenditures) / [Revenues](https://data.ca.gov/dataset/special-districts-revenues) | Thousands of obscure districts w/ taxing power and minimal press scrutiny. |
| D4 | SCO "failed to file / filed late" FTR lists (cities, counties, special districts, retirement systems — multiple datasets, search `_catalog` for "failed to file") | Entities dodging financial transparency requirements = a ready-made red-flag overlay. |

**Fraud angles:** this is exactly the data class that exposed the City of Bell
salary scandal — per-capita spending outliers vs peer entities; year-over-year
spikes in vague categories; districts that stop filing.
Note: D1-D3 CSVs are served from bythenumbers.sco.ca.gov (Socrata export links).

## Theme E — Health facility finances (HCAI) — second wave

| # | Dataset | Why |
|---|---------|-----|
| E1 | [Hospital Quarterly Financial & Utilization Report](https://data.ca.gov/dataset/hospital-quarterly-financial-utilization-report-sum-of-four-quarters) | Hospital-level revenue/cost/utilization. |
| E2 | [Hospital Profitability 2009-2013](https://data.ca.gov/dataset/hospital-profitability-2009-2013) | Historical profitability baseline. |

## Independent validation and join-stack refinements (Codex, 2026-07-18)

The live portal pages confirm the main shortlist and suggest four especially useful
additions when we move beyond the first clean-CSV loads:

| Priority | Dataset | Why / join |
|---|---|---|
| **Loaded 2026-07-18** with C5 | [Medi-Cal Managed Care Enrollment Report](https://data.ca.gov/dataset/medi-cal-managed-care-enrollment-report) | Monthly members by plan, county, and plan type from 2007-present. Join to capitation rates to estimate relative fiscal exposure and find abrupt changes. **Rate × enrollment is an estimate, not an actual payment.** |
| **Loaded 2026-07-18**; add to Theme E | [Long-Term Care Integrated Disclosure and Medi-Cal Cost Reports](https://data.ca.gov/dataset/long-term-care-facility-integrated-disclosure-and-medi-cal-cost-report-data-pivot-tables) | 2024 submitted selected financials, 2022 audited baseline, and a derived 2,933-edge ownership table are loaded. `scripts/extract_ltc_workbooks.py` converts the official XLSX files; `analysis/ltc_owner_enforcement_financial_outliers.sql` joins them to enforcement. |
| **Loaded 2026-07-18**; add to Theme E | [Health Facilities State Enforcement Actions](https://data.ca.gov/dataset/health-facilities-state-enforcement-actions) | Citation/penalty-level facility data with violation categories, dates, amounts, and appeals. Join to hospital/LTC financial outliers as an independent risk signal. |
| **Loaded 2026-07-18**; add to C5 | [DMHC Enforcement Actions, Trend](https://data.ca.gov/dataset/enforcement-actions-trend) | Organization, related party, date, penalty, and violation section since 2000. Join resolved plan names to capitation and enrollment data. |

Validation caveats to carry into `DATASETS.md` when these are downloaded:

- Grants Portal award reporting may lag by up to one year; a missing or declining
  year is not necessarily a spending decline.
- The DGS NCB list covers DGS-approved NCB/SCR/LTB requests of **$1 million or
  more** and excludes Department of Technology approvals. It cannot test for
  awards just below $1 million because those records are outside the file.
- FFS provider enrollment is a roster, not claims/payment data. A name/address
  overlap with the S&I list is a lead that requires identifier and date validation.
- Facility reports use different fiscal/reporting periods and may mix preliminary
  and audited data; peer comparisons must normalize both.

Lower-priority context confirmed during validation: the HPD FFS Drug Costs file is
limited to aggregated top-25 lists; the DGS PPE CSV listed on the portal is only
544 bytes; and many Medi-Cal search results are enrollment/demographic counts rather
than payments.

---

## Notable gaps — key data NOT on data.ca.gov (future external sources)

- **State employee salaries** → publicpay.ca.gov (SCO Government Compensation in California; bulk CSV downloads exist)
- **Current state contracts (post-2015)** → Cal eProcure / SCPRS (caleprocure.ca.gov)
- **State budget/expenditure detail** → Open FI$Cal (fiscal.ca.gov open data)
- **Lobbying & campaign finance** → Cal-Access / power search (FPPC) — the "who's connected to whom" layer
- **Business entity registrations** → SOS bizfile — needed to pierce shell companies (officers, addresses)
- **Federal awards to CA entities** → USAspending.gov — cross-check state vendors

## Recommended ingest order

1. **C1 (S&I exclusion list)** — small, and everything else gets checked against it
2. **A1-A4 (grant awards)** — clean CSVs, entity-rich, starts the crosswalk
3. **B1 (non-competitive bids)** + **B2 (purchase orders)** — the contracts core
4. **D1-D3 (local gov finance)** — big but standardized
5. C2-C6, D4, E1-E2 as analyses demand
