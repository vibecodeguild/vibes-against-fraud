# PACS Group California skilled-nursing portfolio

**Status:** high-value active research thread; official investigations remain
ongoing, with no government claim or liability finding disclosed as of the
latest filing reviewed  
**Reviewed:** 2026-07-18  
**Findings:** F-013, F-015  
**Core analysis:** `analysis/ltc_owner_concentration.sql`,
`analysis/ltc_hancock_murray_matched_peers.sql`,
`analysis/ltc_hancock_murray_high_margin_enforcement_candidates.sql`

**Data-acquisition plan:** `docs/PACS_DATA_ACQUISITION.md`

## Why this thread matters

California's 2024 long-term-care ownership filings independently connect Mark
Hancock to 136 facilities and Jason Murray to 135, with 135 facilities naming
both. PACS Group's official SEC filing identifies Murray and Hancock as its
founders and controlling shareholders. The state disclosures therefore provide
a facility-level California map for a company whose California skilled-nursing
billing is the subject of an ongoing U.S. Department of Justice investigation.

This connection warrants focused, document-driven review. It does **not** show
that every mapped facility is a PACS subsidiary for the entire period, that any
facility submitted a false claim, or that the disclosed investigations will
produce a government allegation or finding.

## State-data footprint

The in-process HCAI 2024 filings show:

- Mark Hancock disclosed as a 5%+ owner at 136 facilities.
- Jason Murray disclosed as a 5%+ owner at 135 facilities.
- 135 facilities disclose both names.
- The Hancock-linked facilities report about $2.86 billion in 2024 healthcare
  revenue; the Murray-linked subset reports about $2.82 billion.
- 135 cluster facilities have a December 31, 2024 related-party schedule,
  reporting $193,543,466 in gross transaction amounts across 570 lines.
- `PACS / SUPPORT SERVICES` appears at all 135 and accounts for $156,988,734 in
  gross transaction amounts. The same amount is offset in the adjustment field.
  This must not be described as $157 million of allowable cost or claimed
  reimbursement; the form's sign and adjustment conventions require audit-workpaper
  interpretation.

The ownership count is close to, but should not be mechanically equated with,
PACS's reported California portfolio. Filing dates, facility types, indirect
ownership layers, acquisitions, and separate licenses can all create count
differences.

## Matched-peer result

We matched 124 of the 136 cluster facilities to three-to-five noncluster,
investor-owned skilled nursing facilities in the same county with the closest
average bed counts. Median cluster-minus-peer measures were:

| Measure | Median difference |
|---|---:|
| Revenue per patient day | +13.8% |
| Labor cost per patient day | +9.1% |
| Lease cost per patient day | +8.1% |
| Productive staffing hours per patient day | +0.09 hours |
| Net margin | +3.39 percentage points |
| Gross related-party share of revenue | -0.68 percentage points |
| Historical enforcement actions per 100 beds | -0.46 |
| Death-related actions per 100 beds | 0.00 |
| Historical penalties per bed | -$103 |

The portfolio-level signal is therefore higher revenue and margin, not lower
staffing or higher enforcement at the median. This negative result matters: it
argues against presenting the owner cluster itself as evidence of poor care or
misconduct.

Thirteen facilities combine a net-margin advantage of at least five percentage
points with both higher historical action rates and higher penalties than their
local matched peers. They form a review queue, not a fraud ranking. The first
five by margin difference are Sherwood Oaks Post Acute, Lincoln Meadows Care
Center, San Francisco Post Acute, Redwood Cove Healthcare Center, and Arlington
Gardens Care Center. The reproducible query contains all 13 and the underlying
metrics.

## Official regulatory and accounting disclosures

PACS's [2025 Form 10-K filed February 26, 2026](https://www.sec.gov/Archives/edgar/data/2001184/000200118426000005/pacs-20251231.htm)
states that the following matters remain ongoing and that the investigating
agencies have not asserted claims against the company in connection with them:

- April 8, 2024 DOJ civil investigative demand to Providence Administrative
  Consulting Services and Paradise Valley Healthcare Center concerning possible
  False Claims Act and Anti-Kickback Statute issues involving referrals.
- September 11, 2024 DOJ civil investigative demand concerning PACS's
  California skilled-nursing facilities, Minimum Data Set assessments,
  incentives, Patient-Driven Payment Model rates, and possible false Medicare
  claims.
- September 30, 2024 DOJ civil investigative demand concerning Providence Group
  facilities, including Bishop Care Center, and Medicare claims under the
  COVID-19 1135 hospital-stay waiver.
- February 26, 2025 DOJ subpoena concerning possible false statements and PACS's
  1135-waiver practices, Medicare Part B respiratory and sensory-integration
  therapy billing, insurance-enrollment changes, cost-sharing waivers, and
  Medicare bad-debt reimbursement.
- An SEC Enforcement investigation into accounting, financial reporting,
  disclosures, and internal controls.

PACS's [2024 Form 10-K](https://www.sec.gov/Archives/edgar/data/2001184/000200118425000068/pacs-20241231.htm)
restated its March and June 2024 interim financial statements. It said certain
Medicare Part B respiratory, sensory-integration, and wound-care ultrasound
mist therapy revenue should not have been recognized because collection was not
probable amid regulatory ambiguity and repayment risk. The latest 2025 filing
says the earlier material weaknesses remain unremediated, identifies additional
revenue-process material weaknesses, and reports that management and the
external auditor concluded internal control over financial reporting was not
effective as of December 31, 2025. The financial-statement audit opinion itself
was unqualified.

Frozen official filings:

| File | SHA-256 |
|---|---|
| `data/raw/research_pacs/PACS_2024_Form_10-K.htm` | `20AB7AA8988957CEF89C559E4E9D9A2F25F754666539DA9B809891732A9C9F10` |
| `data/raw/research_pacs/PACS_2025_Form_10-K.htm` | `BCDC40106FC0CA1B8FDC3F0F030D66CD6FC68AD289CC819CE6D63F4BEB42BD64` |

## Highest-value next joins

1. Obtain facility-level Medicare claims, MDS/PDPM case-mix measures, and
   provider ownership/enrollment histories; test California PACS facilities
   against county/size/acuity peers around 2019-2025.
2. Measure 1135-waiver Medicare conversion rates and Part B respiratory/sensory
   therapy utilization at facility level, aligning the windows to the DOJ
   requests.
3. Resolve every address-named related-party landlord LLC to beneficial owners
   and compare rent per bed/day with local peers and facility acquisition dates.
4. Pull HCAI audit adjustments and cost-report workpapers before interpreting
   the Page 10.4 adjustment and amount-claimed fields.
5. Review the 13 facility candidates' action-level records, dates, allegation
   types, appeal outcomes, and penalties rather than relying on lifetime counts.

## Guardrails

- DOJ and SEC investigations are not findings of wrongdoing.
- Securities plaintiffs' allegations and short-seller claims are not treated as
  established facts in this brief.
- HCAI 2024 reports are submitted/in-process and unaudited.
- Historical enforcement counts span varying periods and can reflect facility
  age, size, ownership changes, and reporting practices.
- Gross related-party transactions are disclosures, not automatically allowable
  costs, payments, or improper transfers.
