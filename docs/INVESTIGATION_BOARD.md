# Investigation Board

**Last updated:** 2026-07-18  
**Purpose:** turn the shared data lake into a disciplined queue of reproducible,
high-value investigations. This board ranks where to spend research time; it is
not a ranking of guilt.

All models should read this file after `AGENTS.md`, `AGENT_CLAIMS.md`, and
`FINDINGS.md`. Update it when a decisive test changes a lead's priority or
evidence status.

## Evidence language

Use these labels consistently:

| Label | Meaning |
|---|---|
| **Verified fact** | Directly supported by an authoritative source or reproducible source-data calculation. |
| **Corroborated anomaly** | Multiple independent facts establish an unusual pattern, but not its cause or legality. |
| **Hypothesis** | A plausible explanation or investigative theory that still needs a decisive test. |
| **Explained / closed** | The original suspicious pattern has a documented ordinary explanation; preserve it so no one re-chases it. |

An investigation, subpoena, audit, enforcement action, outlier, relationship,
or data discrepancy is not proof of fraud. Named-entity writing must distinguish
what a source says, what our analysis shows, and what remains unknown.

## Priority score

Each dimension is scored 0-5, for a maximum of 20:

- **E — evidence:** reproducibility and source authority.
- **M — materiality:** dollars, people, programs, and public consequences.
- **T — testability:** whether obtainable data can confirm or reject the theory.
- **A — accountability value:** likelihood that the work can answer a concrete
  public question rather than merely produce another outlier list.

Scores are triage judgments, not statistical probabilities. Re-score when new
evidence arrives.

## Tier 1 — active investigations

| Rank | Thread | Findings | E | M | T | A | Total | Evidence status | Decisive next test |
|---:|---|---|---:|---:|---:|---:|---:|---|---|
| 1 | **PACS Group California skilled nursing** | F-013, F-015 | 5 | 5 | 4 | 5 | **19** | Verified ownership/corporate link; official DOJ/SEC matters remain ongoing; state financial patterns are corroborated but mixed | Obtain facility-level Medicare claims/MDS/PDPM measures and test the exact billing mechanisms and periods named in the official requests against local peers. |
| 2 | **Amity / Epidaurus no-bid growth and influence network** | F-002, F-009-F-011, F-016-F-017 | 5 | 5 | 4 | 5 | **19** | Contract growth and lobbying payments are verified; influence or procurement causation remains a hypothesis | Reconstruct amendment authority and performance deliverables for each of the three ~$100M contract tracks; add campaign receipts and actual CDCR disbursements. |
| 3 | **Open FI$Cal structural coverage holes** | F-020 | 5 | 5 | 4 | 4 | **18** | Verified data-system limitation: only 11.8% of April dollars have visible payees; CDCR and Caltrans are absent from the complete file | Obtain the official participating/excluded department list and legacy-system reconciliation from FI$Cal/DOF; repeat the coverage calculation across several periods. |
| 4 | **CalRecycle masked CRV-related payments** | F-008 | 4 | 5 | 4 | 4 | **17** | Large masked flow verified; program identified; scale/accounting reconciliation remains open | Reconcile FI$Cal entries to CRV fund statements, processor-payment schedules, and budget cash basis. **Claude owns this thread; others should not duplicate it without checking claims.** |
| 5 | **California Grants Portal interagency duplication** | F-012 | 5 | 4 | 5 | 3 | **17** | One complete 24-award cohort and $788.8M overstatement are verified as duplicate publication, not duplicate payment; conservative statewide scan found no second multi-award cohort | Test carefully widened matching for changed amounts/years, generic-title programs, and pass-through recipient changes; control false positives before source verification. |

## Tier 2 — strong program-integrity queues

| Rank | Thread | Findings | E | M | T | A | Total | Current interpretation | Decisive next test |
|---:|---|---|---:|---:|---:|---:|---:|---|---|
| 6 | **Exempt procurement and unknown suppliers** | F-003, F-007 | 4 | 5 | 4 | 3 | **16** | $30.45B of exempt-channel spending went to private suppliers; `Unknown` accounts for $313.5M, but source age and broad statutory exemptions limit inference | Decompose `Unknown` by department, item, fiscal year, and source-system identifier; identify whether names are suppressed, missing, or aggregated. |
| 7 | **Vendors who also lobby** | F-019 | 4 | 5 | 4 | 3 | **16** | Standing crosswalk is live; nine-figure vendor receipts and lobbying-client status are verified, but timing and issue causation are untested | Build per-vendor contract/payment growth and lobbying-spend/issue timelines; start with Deloitte, OnCore, and Accenture and compare against similar non-lobbying vendors. |
| 8 | **Medi-Cal managed-care plan review** | F-014 | 3 | 5 | 3 | 4 | **15** | Useful exposure/enforcement triage; current score mixes legal entities and business lines and is not an improper-payment measure | Classify action-level violations, isolate Medi-Cal-related conduct, and compare county/aid-category rate-cell changes with enrollment and quality outcomes. |
| 9 | **FQHC wrap-payment encounter reconciliation** | F-001 | 4 | 4 | 3 | 4 | **15** | Persistent ~40% record nonmatch is verified; dollars and operational reason are unknown | Acquire provider-level matched/unmatched counts and payment dollars; test whether gaps concentrate by clinic, plan, county, or submission lag. |
| 10 | **Historical facility-penalty open balances** | F-006 | 4 | 3 | 4 | 3 | **14** | $19.48M open-balance inventory is verified, but appeals explain much of it and the snapshot is historical | Age balances by final/appealed status, identify later collections or dismissals, and separate administrative backlog from enforceable debt. |

## Closed, reframed, or negative results

| Thread | Finding | Disposition |
|---|---|---|
| Same-day sub-$10k 3B Industries purchase clusters | F-004 | **Explained / reframed.** No meaningful just-under-threshold concentration; retain the competitive-channel and certification-quality questions only. |
| Excluded-provider exact-name overlap | F-005 | **Negative result.** No exact business-name matches in the tested sources; do not claim this rules out aliases, individuals, historical exclusions, or ownership relationships. |
| PACS portfolio-wide enforcement excess | F-013 | **Negative at the portfolio median.** Matched facilities had slightly lower historical enforcement and penalties; retain only the 13-facility review queue and billing-specific federal questions. |
| AHSC duplicate payment theory | F-012 | **Explained as duplicate publication.** The portal accounting problem is real; duplicate payment is not supported. |

## Immediate work queue

The queue is ordered by the likelihood that the next test will materially change
what we know.

1. **Grant cohort audit:** **conservative scan completed** in
   `analysis/grant_interagency_duplicate_cohort_scan.sql`. Across 34,474 rows,
   only the confirmed AHSC GrantID pair had two or more cross-agency matches.
   The next iteration should widen one dimension at a time and measure false
   positives rather than treating every same-amount generic grant as a duplicate.
2. **PACS claims-data acquisition map:** **completed in
   `docs/PACS_DATA_ACQUISITION.md`.** Next, acquire the public Phase 1 CMS files
   and build the dated CCN/NPI/HCAI/ELMS/enrollment-ID crosswalk before deciding
   whether restricted claims access is justified.
3. **Amity contract evidence matrix:** one row per contract track/amendment with
   authority, procurement method, dates, scope, ceiling, deliverables, invoices,
   monitoring reports, and lobbying/campaign timeline.
4. **FI$Cal coverage proof:** turn the April calculation into a multi-period
   department scorecard and draft precise questions for FI$Cal/DOF about excluded
   departments and incompatible accounting bases.
5. **Agency-ready question packets:** **completed as an internal draft in
   `docs/AGENCY_QUESTION_PACKETS.md`.** Refresh each source and verify the records
   custodian before any external use.

## Required investigation packet

Before a thread becomes a report, presentation, referral, or public claim, its
Markdown research brief should contain:

1. The precise public-interest question.
2. Verified facts, each tied to a source or reproducible query.
3. Dollar exposure and data vintage.
4. Named entities plus identity-resolution confidence.
5. The anomaly and its baseline or peer group.
6. Innocent/ordinary explanations tested.
7. Missing evidence and the decisive next test.
8. Agency questions or records-request targets.
9. Limitations, including what the data cannot prove.
10. A status of `hypothesis`, `corroborated anomaly`, `explained`, or
    `ready for external review`.

## Promotion standard

A thread is `ready for external review` only when:

- the material calculation is reproducible;
- identity and time-period alignment are verified;
- at least one independent authoritative source corroborates the core facts;
- obvious ordinary explanations have been checked;
- the language does not convert an anomaly into an allegation; and
- another model can reproduce the result using the paths documented in the
  research brief.
