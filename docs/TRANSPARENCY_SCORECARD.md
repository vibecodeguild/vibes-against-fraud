# California Spending Transparency Scorecard — April 2026

**Interactive version:** [reports/transparency_scorecard.html](../reports/transparency_scorecard.html)
(open in any browser; sortable table of all 136 departments)

**Method:** compares Open FI$Cal's complete Monthly Spending file vs its
vendor-named Monthly Vendor file for April 2026 (FY25 P10). Rebuild data with
`analysis/vendor_invisible_by_department.py`. Relates to finding **F-020**.

## Headline numbers

| Metric | Value |
|---|---|
| Total April 2026 spending in Open FI$Cal | **$40.9B** (178 departments) |
| Spending with a named payee | **$4.81B — 11.7%** |
| Major departments absent from Open FI$Cal entirely | **5+** (CDCR, Caltrans, DMV, DOJ, DWR) |
| CalRecycle payments to payee "CONFIDENTIAL" | **$3.31B/yr** (12-month confirmed, F-008) |

## Departments missing from the system entirely

Not masked — absent. Likely never onboarded to FI$Cal; the site doesn't disclose this.

- Department of Corrections & Rehabilitation (~$14B/yr)
- Caltrans / Department of Transportation (~$15B+/yr)
- Department of Motor Vehicles (~$1.5B/yr)
- Department of Justice (~$1.2B/yr)
- Department of Water Resources (~$3B+/yr)

## Least-visible big spenders (April 2026)

| Department | All spending $M | Payee-named $M | % visible |
|---|---:|---:|---:|
| Health Care Services (DHCS) | 16,091 | 106 | 0.7% |
| Social Services | 6,307 | 186 | 3.0% |
| Education | 5,529 | 718 | 13.0% |
| Employment Development Dept | 2,261 | 69 | 3.1% |
| Developmental Services | 1,602 | 150 | 9.4% |
| University of California (transfers) | 515 | 0 | 0.0% |
| Child Support Services | 513 | 11 | 2.2% |
| State Compensation Insurance Fund | 367 | 0 | 0.0% |
| State Treasurer | 335 | 3 | 0.8% |
| CA Student Aid Commission | 317 | 3 | 1.0% |

## Where the two official products contradict each other

Vendor-named total EXCEEDS the department's total reported spending (impossible
if the files shared an accounting basis):

- First 5 California — 198%
- CalRecycle (Resources Recycling & Recovery) — 187%
- Pesticide Regulation — 165%
- State Summer School for Arts — 168%
- School Facilities Aid Program — 115%
- Housing & Community Development — 107%
- CA School Finance Authority — 104%

## Honest caveats

1. One month of data; percentages will vary month to month.
2. "Invisible" ≠ "improper": payroll aggregates, benefit payments to
   individuals, refunds, and interfund transfers legitimately lack payees.
   This measures **transparency coverage**, not wrongdoing.
3. All 23 CSU campuses show 0% — likely a systemwide reporting convention.
4. The >100% rows mean the Vendor and Spending files use irreconcilable
   accounting bases — which also blocks clean budget reconciliation (see F-008).
