# AHSC Round 8 duplicate reporting in the California Grants Portal

**Status:** confirmed portal reporting artifact; not evidence of duplicate payment  
**Reviewed:** 2026-07-18  
**Finding:** F-012  
**Reproduce:** `analysis/grant_ahsc_round8_reporting_audit.sql`

## Bottom line

The California Grants Portal publishes the same 24 Affordable Housing and
Sustainable Communities (AHSC) Round 8 awards twice: once as Strategic Growth
Council GrantID `49460` and once as Housing and Community Development GrantID
`57624`. The two portal groups contain 48 rows totaling **$1,578,599,038**.
The official Round 8 cohort is 24 awards totaling **$789,799,519**, so a query
that simply sums portal rows overstates the cohort by **$788,799,519**.

This is best understood as interagency duplicate publication. SGC's program
page says AHSC is administered by SGC and implemented by HCD. Portal award rows
are not payment transactions, and nothing reviewed here demonstrates that a
recipient was paid twice.

## Source verification

- [SGC AHSC program page](https://sgc.ca.gov/grant-programs/ahsc/): describes
  the SGC/HCD administration structure.
- [Official SGC Round 8 award summaries](https://www.sgc.ca.gov/grant-programs/ahsc/docs/20240827-AHSC_Round_8_Award_Summaries.pdf):
  24 awards totaling $789,799,519.
- [Official HCD Round 8 award list](https://www.hcd.ca.gov/sites/default/files/docs/grants-and-funding/ahsc/ahsc-award-list-round-8.pdf):
  the same cohort.
- [SGC Round 8 announcement](https://sgc.ca.gov/newsroom/news/2024/08-22/).

Frozen copies:

| File | SHA-256 |
|---|---|
| `data/raw/research_grants/AHSC_Round_8_Award_Summaries.pdf` | `79A2FE3DA82B9F4C5808FA23228065F10C038605195E6B556D352CAA51A97ACF` |
| `data/raw/research_grants/HCD_AHSC_Round_8_Award_List.pdf` | `F2D4190FEE53AF72F38D1480A03438A9F5721AC8D2C97652234823D8014EACCC` |

## Reconciliation

- All 24 SGC rows have a corresponding HCD row for the same Round 8 project.
- Twenty-three pairs have identical award amounts. Those duplicated amounts
  total $771,954,126.
- `Livingston B Street` is the only amount mismatch:
  - SGC PortalID `85262`: $17,845,393
  - HCD PortalID `153858`: $16,845,393
  - both official award documents: $17,845,393
- The HCD portal cohort therefore totals exactly $1,000,000 less than the
  official cohort. This looks like a portal value discrepancy, although an
  undocumented amendment cannot be ruled out from these files alone.

The project-name and recipient strings vary in harmless ways between the two
agency rows. Exact string matching detected only six pairs initially; explicit
cohort reconciliation found all 24. This is an important entity-resolution
lesson for every grant analysis in the project.

## Analytical implications

1. Exclude one side of this cohort from recipient, agency, and statewide grant
   totals unless the question is specifically about portal reporting.
2. Search for other grant programs where a policy agency and implementing
   department publish the same award cohort under different GrantIDs.
3. Treat duplicate-publication detection as a cohort problem, not just an
   exact-title or exact-recipient matching problem.
4. Preserve the $1 million Livingston discrepancy as a data-quality question
   for HCD/SGC, not as an allegation.

## Statewide conservative cohort scan

`analysis/grant_interagency_duplicate_cohort_scan.sql` screened all **34,474**
current portal rows, **947 GrantIDs**, and **63 agencies** for multi-row
cross-agency overlap. It required the same fiscal year and exact amount,
highly similar non-generic project titles, similar recipients unless the title
match was nearly exact, and mutual best row matches.

The only GrantID pair with at least two matches was the already-confirmed SGC
`49460` / HCD `57624` AHSC cohort: 21 automatically matched rows totaling
$713,521,429. The remaining three official AHSC pairs were missed by the
conservative screen because of the known $1 million amount discrepancy and
larger title/recipient presentation differences.

This is a meaningful negative result: no second obvious multi-award
interagency duplicate cohort appeared under conservative thresholds. It does
not rule out duplicates with changed fiscal years, amended or mistyped amounts,
generic project titles, pass-through recipient changes, or single-award overlap.
Broader matching should be tested carefully because generic titles and common
round-number amounts create large false-positive cross-products.
