# Dataset Registry

Every dataset we download from data.ca.gov gets an entry here, whether or not
it panned out. This is how all tools (and the human) know what we have.

Template — copy this block for each new dataset:

```markdown
## <table_name>
- **Title:** <official dataset title on data.ca.gov>
- **Landing page:** <https://data.ca.gov/dataset/...>
- **CSV URL:** <direct download link>
- **Downloaded:** YYYY-MM-DD
- **Rows / columns:** ~N rows, M cols
- **Covers:** <time range, departments, scope>
- **Why we grabbed it:** <one line>
- **Caveats:** <missing years, weird encodings, ambiguous columns, etc.>
- **Status:** loaded | downloaded-not-loaded | evaluated-and-skipped
```

---

## catalog_datasets
- **Title:** data.ca.gov portal catalog (all dataset metadata)
- **Landing page:** https://data.ca.gov (CKAN API: /api/3/action/package_search)
- **CSV URL:** generated locally by `scripts/harvest_catalog.py`
- **Downloaded:** 2026-07-18
- **Rows / columns:** 4,517 rows, 13 cols
- **Covers:** every dataset on the portal as of harvest date
- **Why we grabbed it:** queryable map of the entire portal; snapshot also detects future dataset removals
- **Caveats:** metadata only, not the data itself; raw JSON pages in data/raw/catalog/
- **Status:** loaded

## catalog_resources
- **Title:** data.ca.gov portal catalog (per-file resources)
- **Landing page:** https://data.ca.gov (CKAN API: /api/3/action/package_search)
- **CSV URL:** generated locally by `scripts/harvest_catalog.py`
- **Downloaded:** 2026-07-18
- **Rows / columns:** 30,181 rows, 9 cols
- **Covers:** every downloadable file (URL, format, size) for every dataset
- **Why we grabbed it:** direct download URLs for ingestion; `size` field is often null/stale
- **Status:** loaded

## medical_suspended_ineligible
- **Title:** Provider Suspended and Ineligible List (S&I List)
- **Landing page:** https://data.ca.gov/dataset/provider-suspended-and-ineligible-list-si-list
- **CSV URL:** https://data.chhs.ca.gov/dataset/8f70e05d-baa5-4296-a5ab-36318d530670/resource/48630a37-b5ba-4d3d-af54-e82b30e658a0/download/suspended-ineligible-list-june-2026.csv
- **Downloaded:** 2026-07-18
- **Rows / columns:** 23,229 rows, 11 cols
- **Covers:** all providers suspended/excluded from Medi-Cal (June 2026 vintage); names, AKA/DBA, addresses, license/provider numbers, suspension dates
- **Why we grabbed it:** the state's own fraud-exclusion list — cross-reference target for every other dataset
- **Caveats:** person-level data — findings rules apply doubly; multi-line header on the AKA/DBA column; a junk `column10`; addresses are free-text multi-valued
- **Status:** loaded

## grant_awards_2022_2023 / grant_awards_2023_2024 / grant_awards_2024_2025
- **Title:** California Grants Portal Grant Awards (per fiscal year)
- **Landing pages:** https://data.ca.gov/dataset/california-grants-portal-grant-awards-2022-2023 (and -2023-2024, -2024-2025)
- **Downloaded:** 2026-07-18
- **Rows / columns:** 11,698 / 15,208 / 7,568 rows, 22 cols each
- **Covers:** all awards reported to grants.ca.gov: agency, program, recipient name+type, amounts, project dates/abstract, counties served
- **Why we grabbed it:** the statewide "who receives grant money" spine; entity-rich (RecipientName)
- **Caveats:** `TotalAwardAmount`/`MatchingFundingAmount` are VARCHAR (contain $ and commas — clean before math); FY24-25 file still growing (updated daily); recipient names unnormalized
- **Status:** loaded

## grants_offered
- **Title:** California Grants Portal — Grants Offered
- **Landing page:** https://data.ca.gov/dataset/california-grants-portal
- **Downloaded:** 2026-07-18
- **Rows / columns:** 1,966 rows, 36 cols
- **Covers:** every grant opportunity posted on grants.ca.gov (open + closed), funding estimates, deadlines
- **Why we grabbed it:** join to awards to measure competition levels per program
- **Caveats:** many free-text money fields (`EstAvailFunds` etc. are VARCHAR)
- **Status:** loaded

## contracts_ncb
- **Title:** DGS-Approved Non-Competitive Bids
- **Landing page:** https://data.ca.gov/dataset/dgs-approved-non-competitive-bids
- **Downloaded:** 2026-07-18 (June 2026 month-end file)
- **Rows / columns:** 475 rows, 8 cols
- **Covers:** DGS-approved no-bid contract requests: requesting org, contractor, original/amended amounts, acquisition type
- **Why we grabbed it:** the no-bid contracts list — core fraud/waste target
- **Caveats:** source XLSX had data starting at row 3 with Excel serial dates; ingested from `dgs_noncompetitive_bids_extracted.csv` (conversion in scratch script, dates converted via +DATE '1899-12-30'). Original XLSX kept in data/raw/. Some rows have $0 amounts (SCR type = special category requests?). Only ~475 rows — this is approvals, not all contracts
- **Status:** loaded

## contracts_etp_covid_pilot / _response / _respond
- **Title:** ETP COVID-19 Contracts (3 resources)
- **Landing page:** https://data.ca.gov/dataset/etp-covid-19-contracts
- **Downloaded:** 2026-07-18
- **Rows / columns:** 574 rows x 7 cols each
- **Covers:** Employment Training Panel COVID-era training contracts: company, status, approved amount
- **Why we grabbed it:** emergency spending = elevated fraud risk
- **Caveats:** all three resources have 574 rows — suspicious; likely the same underlying list published thrice with a different flag column (verify before analysis!). `APPROVED AMOUNT` is VARCHAR. Static since 2021
- **Status:** loaded

## purchase_orders_2012_2015
- **Title:** Purchase Order Data (SCPRS)
- **Landing page:** https://data.ca.gov/dataset/purchase-order-data
- **Downloaded:** 2026-07-18
- **Rows / columns:** 344,504 rows, 32 cols
- **Covers:** statewide purchase orders FY2012-2015: department, supplier name+code+zip, acquisition type/method (competitive, NCB, exempt, LPA...), item, quantity, prices, UNSPSC classification, CalCard flag
- **Why we grabbed it:** the pattern-detection workhorse — split purchases, threshold gaming, vendor concentration
- **Caveats:** decade old (current data lives in Cal eProcure — see FUTURE_WORK.md); `Unit Price`/`Total Price` are VARCHAR with $; there is a literal column named `REMOVE AMERISOURCE` (publisher artifact — someone filtered a pharma distributor; check whether Amerisource rows are absent/flagged)
- **Status:** loaded

## SCO local government finance (PARTIAL — bythenumbers 503)
- **Titles:** City/County Expenditures & Revenues, Special Districts Expenditures/Revenues
- **Landing pages:** https://data.ca.gov/dataset/city-expenditures (and county-, special-districts- variants)
- **CSV URLs:** bythenumbers.sco.ca.gov/api/v3/views/{ju3w-4gxp,rrtv-rsj9,uctr-c2j8,emxv-k8xv,m9u3-wdam}/export.csv
- **Attempted:** 2026-07-18 — bythenumbers.sco.ca.gov returned HTTP 503 on every endpoint (both v3 and legacy rows.csv, with/without browser UA). Multiple agents hit this; do not leave 2.5KB HTML stubs in `data/raw/` (delete if present).
- **Workaround note:** Street/Road annual reports (below) were available via data.ca.gov CKAN datastore dump even while bythenumbers was down.
- **Status:** downloaded-not-loaded → RETRY LATER for city/county/special-district FTRs

## medi_cal_managed_care_enrollment
- **Title:** Medi-Cal Managed Care Enrollment Report
- **Landing page:** https://data.ca.gov/dataset/medi-cal-managed-care-enrollment-report
- **CSV URL:** https://data.chhs.ca.gov/dataset/c6ccef54-e7a9-4ebd-b79a-850b72c4dd8c/resource/95358a7a-2c9d-41c6-a0e0-405a7e5c5f18/download/open-data-portal-managed-care-enrollment-count-june-2026.csv
- **Downloaded:** 2026-07-18
- **Rows / columns:** 31,178 rows, 8 cols
- **Covers:** Monthly enrollment from 2007-01 through 2026-06 by plan type, county, and plan name
- **Why we grabbed it:** Join to managed-care capitation rates to estimate relative fiscal exposure and to DMHC enforcement actions for an independent regulatory-history signal.
- **Caveats:** `Count of Enrollees` is raw VARCHAR with spaces and thousands separators. The source has a trailing delimiter, producing an always-null `column7`; `--force-header` was required because automatic header detection failed. Use `v_medi_cal_managed_care_enrollment` for typed months/counts and without the empty field. Enrollment multiplied by a capitation rate is an estimate, not an actual payment.
- **Status:** loaded

## dmhc_enforcement_actions
- **Title:** Enforcement Actions, Trend
- **Landing page:** https://data.ca.gov/dataset/enforcement-actions-trend
- **CSV URL:** https://data.chhs.ca.gov/dataset/0e8201b1-0311-47e8-b76c-e43915cb562e/resource/bf9fdab6-76cf-4ee0-82ad-3c0f3e218a46/download/enforcement-action-trends.csv
- **Downloaded:** 2026-07-18
- **Rows / columns:** 5,435 rows, 11 cols
- **Covers:** DMHC enforcement actions dated 2000-07-03 through 2026-05-22; 238 distinct organization names in this snapshot
- **Why we grabbed it:** Join resolved health-plan and organization names to Medi-Cal enrollment/capitation data and compare regulatory history with plan growth and fiscal exposure.
- **Caveats:** Name resolution to DHCS plan names requires review. Penalties and enforcement outcomes are independent risk signals, not proof that Medi-Cal payments were improper. Action links point to external detail pages whose availability may change.
- **Status:** loaded

## medi_cal_capitation_* (seven model tables)
- **Title:** Medi-Cal Managed Care Capitation Rates by Managed Care Plan Models
- **Landing page:** https://data.ca.gov/dataset/medi-cal-managed-care-capitation-rates-by-managed-care-plan-models
- **CSV URLs:** Seven resources from the landing page: County Organized Health Systems, Geographic Managed Care, PACE, Regional/Rural Expansion, SCAN, Single Plan, and Two-Plan; exact resource URLs are preserved in `catalog_resources` and the `_catalog` source files.
- **Downloaded:** 2026-07-18
- **Rows / columns:** 13,111 total rows across seven raw tables: COHS 3,262×9; GMC 1,045×9; PACE 1,880×10; Regional 2,393×9; SCAN 108×8; Single Plan 414×8; Two-Plan 4,009×9
- **Covers:** Monthly capitation rate ranges by model, county, plan/organization, category of aid, and rating period. Overall calendar coverage is 2021–2026; COHS currently ends in 2025 and Single Plan begins in 2024.
- **Why we grabbed it:** Combine rate cells with managed-care enrollment to estimate relative fiscal exposure and compare plan/county changes, then add DMHC enforcement history as an independent signal.
- **Caveats:** Rates are not actual payments and vary by category of aid and effective period. Raw currency fields are VARCHAR in several resources. SCAN has no plan-name column; Single Plan has no midpoint; PACE adds AWOP. Use `v_medi_cal_capitation_rates` for a typed, unioned schema that preserves these missing fields as nulls. The publisher's methodology readme is frozen at `data/raw/medi_cal_capitation_README.md`.
- **Status:** loaded

## medi_cal_ffs_providers
- **Title:** Profile of Enrolled Medi-Cal Fee-for-Service (FFS) Providers
- **Landing page:** https://data.ca.gov/dataset/profile-of-enrolled-medi-cal-fee-for-service-ffs-providers
- **CSV URL:** CHHS datastore dump of resource `d652b210-ec3d-4a92-b7e0-e55c3dcbc7dc` (direct file download returned 403 from this environment; dump worked). Landing-page file name: `medi-cal-ffs-provider-listing_07_14_26_v2.csv`
- **Downloaded:** 2026-07-18 by **Grok**
- **Rows / columns:** 359,899 rows, 48 cols (~288k distinct Legal_Name; ~292k NPI)
- **Covers:** FFS-enrolled providers as of ~2026-07-14 (PMF snapshot): provider number, NPI, legal name, type/specialty codes, address, county, languages, accessibility flags, lat/lon. Does **not** include managed-care network providers.
- **Why we grabbed it:** Provider universe + NPI join key for S&I exclusion list, EHR payments, and future claims/entity resolution.
- **Caveats:** Enrollment roster, not paid claims. Datastore dump includes a leading `_id` column. Direct CHHS CSV URL may 403 without browser cookies; prefer `https://data.chhs.ca.gov/datastore/dump/<resource_id>`.
- **Status:** loaded

## ehr_incentive_payments_providers
- **Title:** EHR Incentive Program Payments — Providers
- **Landing page:** https://data.ca.gov/dataset/ehr-incentive-program-payments-providers
- **CSV URL:** https://gis.dhcs.ca.gov/api/download/v1/items/a58152870fbb48acaeb4f2c1a1aa0602/csv?layers=0
- **Downloaded:** 2026-07-18 by **Grok**
- **Rows / columns:** 25,691 rows, 22 cols
- **Covers:** Medi-Cal EHR incentive payments to eligible professionals: NPI, specialty, business address, program/payment years, payee, total payments (~$796M summed in raw `total_paym`)
- **Why we grabbed it:** Named recipients + dollar amounts; crosswalk via NPI to FFS roster and S&I list.
- **Caveats:** ArcGIS export truncates many column names (`Provider_N`, `Payment__1`, `total_paym`, `total_rece`). Closed/legacy incentive program — good for practice joins, not current ops fraud.
- **Status:** loaded

## ehr_incentive_payments_hospitals
- **Title:** EHR Incentive Program Payments — Hospitals
- **Landing page:** https://data.ca.gov/dataset/ehr-incentive-program-payments-hospitals
- **CSV URL:** https://gis.dhcs.ca.gov/api/download/v1/items/e175f359277641348b019da88519fe8d/csv?layers=0
- **Downloaded:** 2026-07-18 by **Grok**
- **Rows / columns:** 323 rows, 21 cols
- **Covers:** Hospital EHR incentive payments: name, NPI, CCN, address, program type, total_payments (~$793M sum), last payment year
- **Why we grabbed it:** Facility-level dollars; join to HCAI hospital datasets later.
- **Caveats:** Same ArcGIS/legacy-program caveats as provider file. Small N.
- **Status:** loaded

## dgs_leases
- **Title:** Lease (Statewide Property Inventory)
- **Landing page:** https://data.ca.gov/dataset/lease
- **CSV URL:** https://gis.data.ca.gov/api/download/v1/items/8a664a5ab7d148c7907debe4bae4f001/csv?layers=0
- **Downloaded:** 2026-07-18 by **Grok**
- **Rows / columns:** 1,947 rows, 18 cols
- **Covers:** State-leased structures: agency, lessor, address, city/county, lease number, structure name, lat/lon
- **Why we grabbed it:** Real-estate footprint for waste/underuse analyses; lessor concentration.
- **Caveats:** Inventory/location oriented — **no rent amounts** in this extract (check LeaseUse or SPI for cost fields if needed). ArcGIS export.
- **Status:** loaded

## sco_street_expenditures
- **Title:** Street — Expenditures (Cities Street Annual Report)
- **Landing page:** https://data.ca.gov/dataset/street-expenditures
- **CSV URL:** data.ca.gov datastore dump `https://data.ca.gov/datastore/dump/544e0ff5-8b8e-443b-822f-9673408c743b` (bythenumbers export was 503)
- **Downloaded:** 2026-07-18 by **Grok**
- **Rows / columns:** 165,851 rows, 11 cols
- **Covers:** City street-related expenditure line items (Entity Name, Fiscal Year, Category/Subcategory, Line Description, Value, Zip Code). FY range present in file ~2017–18 forward per portal notes.
- **Why we grabbed it:** Infrastructure spend outliers while full city FTR expenditures were blocked by SCO 503.
- **Caveats:** `Value` is VARCHAR. Datastore dump adds `_id`. Loaded with `strict_mode=false` after strict parse failed — spot-check values. Not contractor-level.
- **Status:** loaded

## sco_road_expenditures
- **Title:** Road — Expenditures (Counties Road Annual Report)
- **Landing page:** https://data.ca.gov/dataset/road-expenditures
- **CSV URL:** data.ca.gov datastore dump `https://data.ca.gov/datastore/dump/bb133695-8084-4e68-916c-302fa2a96229`
- **Downloaded:** 2026-07-18 by **Grok**
- **Rows / columns:** 24,592 rows, 11 cols
- **Covers:** County road expenditure line items (same schema family as street expenditures).
- **Why we grabbed it:** County infrastructure spend companion to street file / Theme D.
- **Caveats:** Same VARCHAR `Value` and strict_mode fallback as street file.
- **Status:** loaded

## medi_cal_fqhc_wrap_encounters
- **Title:** Federally Qualified Health Center Wrap Payment and Managed Care Encounter
- **Landing page:** https://data.ca.gov/dataset/federally-qualified-health-center-wrap-payment-and-managed-care-encounter
- **CSV URL:** https://data.chhs.ca.gov/dataset/8f648030-6285-4613-8a57-61ca0816e219/resource/7c4b8fa3-680e-44d3-bf23-b1c9a17f40d2/download/suppression_wrap_payment_2021-2023-_cdo.csv
- **Downloaded:** 2026-07-18 by **Codex**
- **Rows / columns:** 3,354 rows, 9 cols; 1,117 NPIs and 509 reported facility names
- **Covers:** Calendar years 2021-2023, with FQHC NPI, counts of wrap-payment records, managed-care encounters, matched records, and the publisher's match percentage
- **Why we grabbed it:** NPI-keyed reconciliation data can identify persistent facility-level encounter-matching gaps and joins exactly to the current FFS provider roster (1,073 of 1,117 NPIs, 96.06%).
- **Caveats:** Despite the field name, `Wrap Payment` is a **count of records**, not a dollar amount. Low matching is a reconciliation/data-quality signal, not proof of an improper payment. There are 155 rows without a wrap count and 253 without a match percentage; 27 rows have publisher annotations. Use `v_medi_cal_fqhc_wrap_encounters` for typed counts and decimal rates.
- **Status:** loaded

## health_facility_enforcement_actions
- **Title:** Health Facilities State Enforcement Actions
- **Landing page:** https://data.ca.gov/dataset/health-facilities-state-enforcement-actions
- **XLSX URL:** https://data.chhs.ca.gov/dataset/1e1e2904-1bfb-448c-97e1-cf3e228c9159/resource/7c885969-3349-427f-8696-fba4374cd7f8/download/sea_final_20240730.xlsx
- **Downloaded:** 2026-07-18 by **Codex**
- **Rows / columns:** 20,550 rows, 31 cols; 2,710 distinct facility IDs
- **Covers:** State citations and administrative penalties issued 1998-05-27 through 2024-06-28, including facility ID/name, violation dates and categories, appeal status, initial/final penalty, offsets, collections, and balance due
- **Why we grabbed it:** Independent facility-level regulatory history can be joined by nine-digit FACID to licensed-facility and future HCAI/LTC financial data.
- **Caveats:** The downloadable workbook is a historical snapshot through June 2024 even though the portal metadata was refreshed later. Open balances may reflect appeals, payment timing, adjustments, collections, or stale status—not nonpayment. The source XLSX, official dictionary, and lookup workbook are frozen in `data/raw/`; `scripts/extract_health_facility_enforcement.py` creates the ingestion CSV. The converter enforces the publisher's nine-digit text FACID so leading zeroes survive. Use `v_health_facility_enforcement_actions` for analysis-friendly names.
- **Status:** loaded

## fiscal_vendor_txn_fy25p10 (+ fiscal_vendor_transactions combined table)
- **Title:** Open FI$Cal Monthly Vendor Transaction Files
- **Landing page:** https://open.fiscal.ca.gov/monthly_vendor_transaction.html
- **CSV URL:** blob store manifest — see docs/FUTURE_WORK.md §2c for the pointer URL
- **Downloaded:** 2026-07-18 by Claude
- **Rows / columns:** combined table `fiscal_vendor_transactions`: **3,500,881 rows x 27 cols** = 12 months (May 2025–Apr 2026), $66.6B, 40,018 distinct vendor names; plus standalone validation table fiscal_vendor_txn_fy25p10. Extend via `scripts/harvest_fiscal.py --last N --ingest` (dedupes by source_file)
- **Covers:** every vendor-named payment transaction in the state accounting system: agency, department, vendor, fund, program, account category, amount, accounting date. One month ≈ $4.8B / ~15k vendors / 148 depts
- **Why we grabbed it:** the post-2015 spending spine we thought was missing — current through April 2026, replaces stale purchase_orders_2012_2015 for present-day analysis
- **Caveats:** vendor-named files are a SUBSET of all spending (transactions without vendor names live in the separate Spending files); site banner claiming "no data after May 2021" is stale — the blob manifest is current. VENDOR_NAME is uppercase raw text → needs entity crosswalk pass
- **Status:** loaded (1 month standalone + combined table filling)

## d_spending_by_dept_fy25p10 (aggregate; raw 1.45GB CSV in data/raw/fiscal/)
- **Title:** Open FI$Cal Monthly Spending Transaction File, April 2026 (complete, no vendor names)
- **Landing page:** https://open.fiscal.ca.gov/monthly_spending_transaction.html (manifest: MonthlySpendingTransactionPointer.csv on same blob store as vendor files)
- **Downloaded:** 2026-07-18 by Claude
- **Rows / columns:** raw file ~1.45GB (Spending_FY25P10.csv, kept in data/raw/fiscal/, NOT fully ingested); materialized per-department aggregate d_spending_by_dept_fy25p10 (178 depts, $40.9B)
- **Covers:** ALL April 2026 spending transactions incl. those without vendor names
- **Why we grabbed it:** F-020 quantification — vendor files turn out to cover only 11.8% of spending dollars
- **Caveats:** CDCR and Caltrans absent entirely (never onboarded to FI$Cal?); accounting basis does not reconcile with the Vendor files for some depts (CalRecycle 187%, HCD 107% "visible"); re-aggregate from raw CSV if other cuts needed (analysis/vendor_invisible_by_department.py)
- **Status:** aggregated (raw on disk)

## ltc_financial_selected_2024
- **Title:** Long-Term Care Facility Integrated Disclosure and Medi-Cal Cost Report Data — 2024 Selected Submitted Data
- **Landing page:** https://data.ca.gov/dataset/long-term-care-facility-integrated-disclosure-and-medi-cal-cost-report-data-pivot-tables
- **Downloaded:** 2026-07-18 by **Codex**
- **Rows / columns:** 1,297 report rows, 288 cols; 1,265 distinct HCAI facility IDs
- **Covers:** Facility identity, ownership/control, beds and patient days, revenue by payer, healthcare expenses, net income, lease and related-party balances, assets/liabilities, staffing hours, wages, and turnover.
- **Why we grabbed it:** Join facility economics and related-party indicators to ownership disclosures and CDPH enforcement history; rank cost-per-day, margin, lease, staffing, and regulatory-history combinations.
- **Caveats:** Every 2024 row is marked `In Process`; this is submitted, unaudited data. Some facilities have multiple reports ending in 2024, so `v_ltc_facility_financial_enforcement_2024` selects the latest report end date. The official XLSX is preserved unchanged; `scripts/extract_ltc_workbooks.py` creates the ingestion CSV.
- **Status:** loaded

## ltc_financial_selected_2022
- **Title:** Long-Term Care Facility Integrated Disclosure and Medi-Cal Cost Report Data — 2022 Audited Selected Data
- **Landing page:** https://data.ca.gov/dataset/long-term-care-facility-integrated-disclosure-and-medi-cal-cost-report-data-pivot-tables
- **Downloaded:** 2026-07-18 by **Codex**
- **Rows / columns:** 1,356 report rows, 221 cols; 1,304 distinct HCAI facility IDs
- **Covers:** Audited 2022 companion fields used as a financial baseline for the 2024 submissions.
- **Why we grabbed it:** Gives a safer comparison year for revenue, income, and lease changes instead of treating the in-process 2024 snapshot in isolation.
- **Caveats:** The 2022 and 2024 schemas differ, especially payer-day and contractual-adjustment fields. Analyses should compare only harmonized columns and select the latest report end date per facility.
- **Status:** loaded

## ltc_ownership_relationships_2024
- **Title:** Derived ownership and parent relationships from the 2024 LTC complete submitted workbook
- **Source:** Same LTC landing page above; generated from the official complete workbook using the publisher's Page/Column/Line label workbook
- **Downloaded / derived:** 2026-07-18 by **Codex**
- **Rows / columns:** 2,933 disclosed relationships, 17 cols; 1,143 distinct facilities
- **Covers:** Parent organization plus the repeated disclosure fields for owners with at least 5% equity, retaining facility ID/name/address and relationship detail.
- **Why we grabbed it:** Turns an 8,755-column filing workbook into a tractable facility-to-owner edge list for ownership-network and co-ownership analysis.
- **Caveats:** Names are self-reported free text and have not been identity-verified. Common names, spelling variants, trusts, and layered LLCs can split or wrongly appear to unite entities. The 2024 source is in process; this table is derived, not a separate publisher product.
- **Status:** loaded

## ltc_related_party_transactions_2024
- **Title:** Derived related-party transaction schedules from the 2024 LTC complete submitted workbook
- **Source:** Same LTC landing page above; generated from Page 10.4 of the official complete workbook using the publisher's Page/Column/Line label workbook
- **Downloaded / derived:** 2026-07-18 by **Codex**
- **Rows / columns:** 10,307 transaction lines, 14 cols
- **Covers:** Related-party name, goods/services description, gross transaction and healthcare amounts, adjustment fields, amount claimed, facility identity, and report end date.
- **Why we grabbed it:** Tests whether concentrated ownership clusters have unusual related-party service, interest, lease, or home-office transactions and preserves line-level detail hidden inside the 8,755-column source workbook.
- **Caveats:** The source is submitted/in-process and unaudited. Facilities can have multiple reports ending in 2024; join analyses should select the latest report. Gross transaction, adjustment, and amount-claimed fields have form-specific sign conventions and must not be treated as equivalent to cash paid, allowable cost, or reimbursement without workpaper guidance. This table is derived, not a separate publisher product.
- **Status:** loaded

## licensed_facility_crosswalk
- **Title:** Licensed Facility Crosswalk — October 2024
- **Landing page:** https://data.ca.gov/dataset/licensed-facility-crosswalk
- **Downloaded:** 2026-07-18 by **Codex**
- **Rows / columns:** 15,553 rows, 15 cols; 10,693 distinct HCAI IDs and 14,746 distinct ELMS facility IDs among rows having both
- **Covers:** Cross-system identifiers for ELMS/CDPH, HCAI, ASPEN, CCN, NPI, license number, facility name/type, and parent-facility relationship.
- **Why we grabbed it:** Bridges HCAI LTC financial/ownership filings to the ELMS `FACID` used in state enforcement actions. It maps 1,252 of the 1,265 facilities in the latest 2024 financial selection.
- **Caveats:** Relationships can be one-to-many because campuses and licensed components differ across systems. Join through distinct HCAI/ELMS pairs and aggregate enforcement before joining financial rows to avoid multiplying actions.
- **Status:** loaded

## pay_state_2024 / pay_city_2024 / pay_county_2024 / pay_specialdistrict_2024
- **Title:** Government Compensation in California (SCO publicpay), 2024 raw exports
- **Landing page:** https://publicpay.ca.gov (raw export: https://gcc.sco.ca.gov/Reports/RawExport.aspx)
- **Downloaded:** 2026-07-18 by Claude
- **Rows / columns:** 269,763 state / 345,097 city / 416,950 county / 183,160 special-district rows x 29 cols = 1,214,970 position-level records
- **Covers:** calendar 2024: employer, department, position, wages (regular/OT/lump/other/total), retirement+health contributions, pension formula, elected-official flag, employer population
- **Why we grabbed it:** the Bell-playbook layer — compensation outliers vs peer entities; also partially substitutes for the still-down SCO bythenumbers city/county finance data
- **Caveats:** raw files are cp1252-encoded (ingested from *_utf8.csv repaired copies; originals kept). Position-level, NO employee names (SCO publishes positions, not names). County file auto-typed some pay columns BIGINT (integer dollars). 2009-2023 + CSU/UC/K12/courts exports exist at same URL pattern for backfill
- **Status:** loaded (4 tables)

## lobby_* + calaccess_* (CAL-ACCESS lobbying layer, 8 tables)
- **Title:** CAL-ACCESS raw data export — lobbying subset
- **Landing page:** https://www.sos.ca.gov/campaign-lobbying/cal-access-resources (zip: https://campaignfinance.cdn.sos.ca.gov/dbwebexport.zip)
- **Downloaded:** 2026-07-18 by Claude (nightly export dated 2026-07-18 09:04 UTC; 1.49GB zip kept in data/raw/calaccess/)
- **Tables:** lobby_registrations (98,949) · lobby_employers (642,033) · lobby_payments (847,387) · lobby_expenses (265,608) · lobby_campaign_contribs (124,020) · calaccess_filer_names (1,341,755) · calaccess_filer_filings (2,899,923) · lobby_disclosure_covers (562,683)
- **Covers:** ~2000-present: who employs which lobbying firm, quarterly payments (F625), activity expenses, campaign contributions reported on lobby filings, filer id→name crosswalk
- **Why we grabbed it:** THE connection layer — vendors/grantees who lobby the agencies paying them. First payoff: complete Amity lobbying timeline (F-009 update)
- **Caveats:** TSVs are cp1252-ish (loaded latin-1 except FILERNAME which needed cp1252 repair); quote/escape disabled at parse (stray quotes in names); **amendments duplicate rows — always dedupe on MAX(AMEND_ID) per FILING_ID** (see analysis/amity_lobbying_by_firm_year.sql); rebuild/extend via scripts/harvest_calaccess.py. Campaign receipts (RCPT_CD, multi-GB) deliberately NOT loaded yet
- **Status:** loaded (8 tables)

## campaign_receipts
- **Title:** CAL-ACCESS itemized campaign contributions (RCPT_CD)
- **Landing page:** https://www.sos.ca.gov/campaign-lobbying/cal-access-resources (same dbwebexport.zip as lobby_* tables)
- **Downloaded:** 2026-07-18 by Claude
- **Rows / columns:** 19,951,328 rows x 63 cols (~3.8GB raw; utf8-repaired copy in data/raw/calaccess/extracted/)
- **Covers:** ~2000-present itemized contributions to CA campaign committees: contributor name/employer/occupation, amount, date, receiving committee (join FILING_ID -> calaccess_filer_filings -> calaccess_filer_names)
- **Why we grabbed it:** the donations half of the influence layer
- **Caveats:** loaded all_varchar (cast at query time); RCPT_DATE needs strptime('%m/%d/%Y %H:%M:%S %p') fallback; **dedupe MAX(AMEND_ID) per FILING_ID**; contributor names are free text — always corroborate person matches with CTRIB_EMP employer field (see the Amity Okamoto orthodontist trap in analysis/amity_network_campaign_donations.sql)
- **Status:** loaded
