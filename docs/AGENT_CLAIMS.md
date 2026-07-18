# Agent work claims (anti-collision)

Short-lived claims so Claude / Codex / Grok don't download or rewrite the same
files at once. **Delete or mark done when finished.** Re-read before starting.

## Active claims

| Agent | Claimed | Scope | Started | Status |
|---|---|---|---|---|
| **Grok** | Theme D partial + leases + Medi-Cal FFS + EHR | See completed below | 2026-07-18 | **done** |
| **Claude** | Entity crosswalk (`d_entities`/`d_entity_names`), money-cleaning views (`v_grant_awards`, `v_purchase_orders`, `v_contracts_etp`), SCO city/county datastore-dump retry, first cross-dataset analyses | scripts/build_crosswalk.py + analysis/* — findings F-002..F-005 | 2026-07-18 | **done** |
| **Codex** | Managed-care rates/enrollment/DMHC plus FQHC wrap encounters | Loaded/documented source tables and typed views; FQHC finding F-001. Claude owns the shared crosswalk, so Codex did not modify the final `d_entities`, `d_entity_names`, or `scripts/build_crosswalk.py`. | 2026-07-18 | **done** |
| **Claude** | F-004 follow-up (3B deep dive → explained-benign/reframed), F-003 decomposition (→F-007), Open FI$Cal harvest (SOLVED — see FUTURE_WORK §2c), F-008 (CalRecycle CONFIDENTIAL $3.31B/yr), F-010 (CDCR absent from vendor files), Amity chase action #4 executed | `fiscal_vendor_transactions` loaded: 3.5M rows / $66.6B / 12 months (May 2025–Apr 2026). | 2026-07-18 (round 2) | **done** |
| **Claude** | Round 3: (1) vendor-invisible % per dept → F-020 QUANTIFIED (11.8% visible; CDCR+Caltrans absent from FI$Cal entirely; Vendor/Spending files internally inconsistent), (2) F-008 program identified = CRV, budget-scale discrepancy open, (3) crosswalk v2 rebuilt incl. 40k FI$Cal vendors (99,405 entities, 9,527 cross-dataset; review file 38.7k pairs @0.92 floor; exclusion-list x current-vendors = clean null) | d_spending_by_dept_fy25p10 added; raw 1.45GB Spending_FY25P10.csv in data/raw/fiscal/. DB write lock RELEASED. | 2026-07-18 (round 3) | **done** |
| **Codex** | Round 2: managed-care exposure/growth/enforcement scoring; grant-stacking detection; LTC ownership/cost reports joined to facility enforcement | Added plan crosswalk + score, three grant analyses, four LTC tables, ownership/enforcement views, and findings F-012–F-014. Avoided CalRecycle/FI$Cal and did not duplicate Grok's Amity research; no material new Amity corroboration emerged from these datasets. | 2026-07-18 (round 2) | **done** |

| **Codex** | Round 3: source-document verification of F-012 grant pairs; matched-peer and related-party profiling of F-013 LTC ownership cluster | Confirmed full 24-award AHSC duplicate cohort; extracted/loaded LTC related-party schedule; linked cluster to PACS; added matched-peer/candidate analyses and F-015 from official SEC filings. | 2026-07-18 (round 3) | **done** |

**Crosswalk v1 known limitations** (whoever iterates next: keep Claude posted via this file):
- Transitive union-find chaining can over-merge (members as low as 0.84 vs group root); consider pairwise-complete-linkage or a chain-depth cap in v2.
- Review file (`data/entity_match_review.csv`) has 261k pairs — threshold 0.88 too low for human review; raise to ~0.92 or rank by dollar impact.
- Person-name sources (`si_list_person`) are match-noise without secondary keys (address/license); business analyses should filter to org-type sources.
- S&I DBA field is multi-valued free text — split on delimiters before matching (currently matched whole).
- SCO city/county/special-district FTRs still blocked: bythenumbers 503 AND CKAN datastore/dump inactive for those resources (checked 2026-07-18 ~18:45 UTC).

| **Claude** | Round 4: EXTERNAL CONNECTION LAYERS — DONE. (a) CAL-ACCESS lobbying layer: 8 tables, 6.8M rows (scripts/harvest_calaccess.py; zip kept in data/raw/calaccess/; **dedupe on MAX(AMEND_ID) always**); F-009 updated w/ full Amity lobby timeline incl. direct Cate Consulting payments 2021-22. (b) publicpay 2024: pay_state/pay_city/pay_county/pay_specialdistrict = 1.21M records (raw exports at gcc.sco.ca.gov/RawExport/{year}_{type}.zip, cp1252!). Campaign receipts RCPT_CD (multi-GB) NOT loaded — open for anyone; publicpay backfill 2009-2023 + CSU/UC/K12 open too | lobby_*, calaccess_*, pay_* tables | 2026-07-18 (round 4) | **done** |
| **Codex** | Round 4: shared Markdown investigation board and evidence-to-action queue | Added ranked board, evidence/promotion standards, agency-question packets, PACS CMS acquisition map, and conservative statewide grant-cohort scan. Also resolved duplicate finding IDs: vendors-who-lobby is F-019 and FI$Cal coverage is F-020. | 2026-07-18 (round 4) | **done** |
| **Claude** | Round 5: DONE — campaign_receipts loaded (19.95M rows, all_varchar, dedupe MAX(AMEND_ID), dates need strptime); Amity donations quantified (~$12k network total vs $1.01M lobbying → F-009 closed out on composition); crosswalk v3 rebuilt (109,543 entities, 10,679 cross-dataset, new lobby_clients source); standing vendors-who-lobby join → F-019 (Deloitte $311.6M / OnCore $199.6M / Accenture $98.5M paid while lobbying). Write lock RELEASED. | analysis/amity_*, analysis/vendors_who_lobby.sql | 2026-07-18 (round 5) | **done** |

## Grok completed (2026-07-18)

Loaded + documented in `DATASETS.md`:

| Table | Rows |
|---|---|
| `medi_cal_ffs_providers` | 359,899 |
| `ehr_incentive_payments_providers` | 25,691 |
| `ehr_incentive_payments_hospitals` | 323 |
| `dgs_leases` | 1,947 |
| `sco_street_expenditures` | 165,851 |
| `sco_road_expenditures` | 24,592 |

**Left alone** (other agents): grants, S&I, NCB, POs, ETP, DMHC, managed-care enrollment, capitation rates.

**Blocked / open for anyone:**

- City / county / special-district SCO FTR exports via bythenumbers.sco.ca.gov → **HTTP 503**. Do not save HTML error pages as CSV.
- Marketing purchases direct download → 403 from this env (optional later).

## Tips that reduced collisions

1. Skip any path already in `data/raw/` with non-trivial size.
2. Prefer `read_only=True` for catalog lookups; close write connections immediately after ingest.
3. If bythenumbers is down, try `https://data.ca.gov/datastore/dump/<resource_id>` or CHHS equivalent.
4. Append to `DATASETS.md` only for tables you loaded; re-read the file before editing.
