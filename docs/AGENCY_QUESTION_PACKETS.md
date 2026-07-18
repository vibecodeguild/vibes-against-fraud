# Agency question packets

**Last updated:** 2026-07-18  
**Status:** internal research drafts; nothing here has been sent  
**Purpose:** convert high-priority findings into neutral, answerable questions
and narrowly described record categories.

These are not accusations. Before external use, verify every figure against the
linked research brief, specify a practical date range, identify the correct
records custodian, and remove questions already answered by public documents.

## 1. Grants Portal / AHSC Round 8

**Relevant finding:** F-012  
**Research brief:** `docs/RESEARCH_ahsc_round8_duplicate_reporting.md`

### Questions for SGC, HCD, or the California Grants Portal administrator

1. Are SGC GrantID `49460` and HCD GrantID `57624` intended to represent the
   same 24 AHSC Round 8 awards?
2. Does the portal have a cross-agency award identifier that allows users to
   recognize one award reported by multiple agencies?
3. What guidance tells agencies when a jointly administered or pass-through
   award should be reported by more than one entity?
4. Which agency's amount should users treat as authoritative for `Livingston B
   Street`? SGC PortalID `85262` and both official award documents show
   $17,845,393; HCD PortalID `153858` shows $16,845,393.
5. Was the $1 million difference caused by an amendment, data-entry error,
   different funding component, or another documented event?
6. Does the portal perform duplicate-cohort or overlapping-award validation
   before publishing statewide totals?
7. Are other SGC/HCD AHSC rounds or other jointly administered programs
   intentionally reported in the same manner?

### Records or documentation to locate first

- Grants Portal reporting instructions and data dictionary.
- Agency upload/submission history for the two GrantIDs.
- Amendment history for Livingston B Street.
- Any internal duplicate-detection, validation, or reconciliation procedures.
- A list of programs for which more than one agency reports the same award.

## 2. PACS-linked California skilled-nursing facilities

**Relevant findings:** F-013 and F-015  
**Research brief:** `docs/RESEARCH_pacs_group_california_snf.md`  
**Acquisition plan:** `docs/PACS_DATA_ACQUISITION.md`

### Questions for HCAI

1. When will the 2024 `In Process` LTC integrated disclosures be replaced by
   accepted, audited, settled, or otherwise final versions?
2. What are the precise sign conventions and relationships among Page 10.4
   transaction amount, healthcare amount, adjustment, healthcare adjustment,
   and amount claimed?
3. Can multiple reports with 2024 end dates represent partial periods,
   ownership changes, amended filings, or other report types? Which report
   should be treated as controlling?
4. Are audit adjustments, home-office allocations, related-party workpapers,
   and ownership-effective dates available as structured data or releasable
   facility records?
5. Does HCAI validate disclosed related-party names and ownership percentages
   against another state or federal source?

### Questions for CDPH

1. For each facility in the 13-facility review queue, what is the final status
   of historical actions, appeals, corrections, penalties, and balances?
2. Which actions occurred before, during, or after the ownership period that
   produced the 2024 HCAI disclosure?
3. Are action-level inspection reports, plans of correction, and ownership
   histories available by ELMS FACID/CCN in bulk or through a public endpoint?

### Questions for CMS or the Medicare Administrative Contractor

1. Which publicly releasable HCRIS report version—submitted, settled, reopened,
   or another status—controls for each California facility and cost-report year?
2. What provider-level cost-report audit adjustments, reopening notices, and
   settlement records are releasable without beneficiary information?
3. Which public CMS file best identifies historical management-company,
   chain-home-office, and parent-company relationships with effective dates?
4. Can the PAC SNF public-use files distinguish PDPM clinical/case-mix groupings
   at provider level for the years under review, and what suppression rules apply?

Do not ask an agency to confirm wrongdoing or disclose protected beneficiary
claims or ongoing-investigation material. Ask for data definitions, provider
records, report versions, and releasable audit/settlement documentation.

## 3. Open FI$Cal coverage and accounting basis

**Relevant finding:** F-020

### Questions for FI$Cal, DOF, or SCO

1. Which departments and accounting systems are included in each Open FI$Cal
   product, by fiscal year and accounting period?
2. Are CDCR and Caltrans absent because they have not onboarded to FI$Cal,
   because their transactions are published elsewhere, or for another reason?
3. Is there a public machine-readable participating/excluded department list?
4. Why did only 11.8% of April 2026 dollars in the complete Spending file have a
   corresponding vendor-named representation under the current comparison?
5. What accounting basis, filters, adjustment handling, and posting dates differ
   between the Vendor and Spending files?
6. How can a department's vendor-named total exceed its total in the nominally
   complete Spending file—for example, CalRecycle at 187% and HCD at 107% in
   the April comparison?
7. Which fields or source-system identifiers allow users to reconcile the two
   products without double counting?
8. Where can users obtain payee-level spending for departments not represented
   in Open FI$Cal?

### Documentation to request or locate

- Product-specific inclusion/exclusion rules and participating departments.
- Data lineage and reconciliation methodology.
- Legacy-system interface list and planned onboarding schedule.
- Known-issues/change logs for the Vendor and Spending products.
- Official guidance for comparing encumbrances, expenditures, adjustments, and
  cash disbursements.

## 4. Amity / Epidaurus CDCR contract growth

**Relevant findings:** F-002, F-009-F-011, F-016-F-017  
**Research brief:** `docs/RESEARCH_epidaurus_amity_foundation.md`

### Questions for CDCR or DGS

1. What are the complete contract, solicitation, amendment, and noncompetitive
   approval identifiers for the three current Amity/Epidaurus tracks now totaling
   approximately $305 million in ceilings?
2. For each amendment, what changed: service volume, locations, population,
   duration, unit price, performance requirements, or another term?
3. What contemporaneous market analysis or price-reasonableness documentation
   supported each noncompetitive approval or amendment?
4. Which performance measures, monitoring reports, deficiencies, corrective
   actions, and outcome evaluations were required and produced?
5. What amounts were actually invoiced and paid by fiscal year and contract
   track, as distinct from contract ceilings and amendments?
6. Were alternative providers considered, and what capacity or continuity
   constraints limited competition?
7. What conflict-of-interest, post-employment, procurement-integrity, or
   cooling-off reviews were performed for agency officials or representatives
   connected to firms advocating for contractors in this program area?
8. Did registered lobbying activity concern a specific appropriation,
   procurement, amendment, program design, or broader policy matter?

### Records matrix

For each contract track, capture:

| Record category | Required fields |
|---|---|
| Contract/amendment | Identifier, authority, effective date, ceiling, term, locations, scope |
| Noncompetitive approval | Approval date, statutory basis, signatories, market/capacity analysis |
| Performance | Deliverables, units served, outcomes, monitoring, deficiencies, corrective action |
| Payment | Invoice date, service period, amount requested, amount approved, warrant/payment date |
| External activity | Lobbying filer/client/firm, issue code, payment date/amount, public meeting testimony |

Keep registered lobbying and lawful prior government employment separate from
any unsupported claim of procurement influence. The decisive question is whether
documented procurement and performance decisions withstand scrutiny.

## 5. CalRecycle masked payments

**Relevant finding:** F-008  
**Coordination:** Claude owns the active CalRecycle analysis. Do not independently
send, publish, or expand these questions until the claim file and latest research
brief are checked.

### Questions to preserve for the owner

1. What CRV or recycling-program transaction types are represented by payee
   `CONFIDENTIAL` and `Other Special Items of Expense`?
2. Why are business recipients masked, and what statute, privacy rule, or
   system-design decision requires that treatment?
3. How should FI$Cal monthly entries reconcile to CRV fund statements,
   processor payments, handling fees, refunds, accruals, and cash disbursements?
4. Does the monthly scale recur, or does April contain settlement, accrual,
   transfer, or timing effects that make annualization inappropriate?

## External-use checklist

Before using any packet outside the project:

- refresh the source data and date stamp;
- reproduce every number;
- identify the responsible agency and records custodian;
- state whether the question concerns awards, obligations, invoices, payments,
  accounting entries, or estimates;
- include ordinary explanations already tested;
- avoid requests for protected beneficiary/personnel/investigative records unless
  a lawful disclosure path is established; and
- retain the agency's answer and update the research brief, even when it resolves
  the anomaly benignly.
