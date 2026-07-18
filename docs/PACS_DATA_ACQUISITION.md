# PACS California SNF data-acquisition and test plan

**Last updated:** 2026-07-18  
**Parent brief:** `docs/RESEARCH_pacs_group_california_snf.md`  
**Purpose:** map each official regulatory question to the least-restricted data
that can actually test it. This is an acquisition plan, not a conclusion about
PACS or any facility.

## Investigative questions to preserve

The questions below come from PACS's own SEC disclosures about ongoing federal
requests. The filings say government agencies had not asserted claims against
the company in connection with the investigations as of February 26, 2026.

1. Did California PACS facilities have unusual Minimum Data Set assessment or
   PDPM case-mix patterns relative to comparable facilities?
2. Were Medicare Part B respiratory or sensory-integration therapy services
   unusually concentrated by facility, clinician, code, beneficiary, or period?
3. Did use of the COVID-19 section 1135 hospital-stay waiver produce unusual
   Medicare SNF admissions or payer conversions?
4. Were insurance-enrollment changes or cost-sharing waivers associated with
   shifts from Medicaid/long-term residents to Medicare billing?
5. Were Medicare bad-debt and related-party costs reported consistently across
   federal cost reports, state cost reports, and settlement records?

## Phase 1 — public data we can use now

| Source | Official access | Coverage / grain | Primary join key | What it can test | Important limitation |
|---|---|---|---|---|---|
| **CMS Skilled Nursing Facility All Owners** | [CMS dataset/API](https://data.cms.gov/provider-characteristics/hospitals-and-other-facilities/skilled-nursing-facility-all-owners/api-docs) | Monthly ownership/enrollment snapshot; May 2026 version has 280,207 rows and 40 fields | Enrollment/associate IDs; connect to CCN through CMS enrollment files | Confirm current owners, management companies, parent companies, ownership percentages, and association dates | Self-reported current enrollment data; not a complete historical ownership ledger by itself |
| **Nursing Home Care Compare / Provider Data Catalog** | [CMS nursing-home topic](https://data.cms.gov/provider-data/topics/nursing-homes) | Facility, inspection, staffing, quality, ownership, penalty, and payment-denial files; archived snapshots available | CCN | Federal peer baselines, staffing, inspection severity, MDS/claims quality measures, fines, and payment denials | Public measures are aggregated and sometimes rolling; they do not expose claim- or assessment-level decisions |
| **Nursing Home Chain Performance Measures** | [CMS chain dataset](https://data.cms.gov/quality-of-care/nursing-home-chain-performance-measures) | Monthly chain aggregates based on shared PECOS owners/control entities | CMS chain/ownership grouping plus CCN crosswalk | Independent federal comparison of PACS-linked chain staffing, inspection, enforcement, MDS, claims, and QRP measures | Chain grouping can differ from California ownership disclosures and may combine facilities across states |
| **Medicare Post-Acute Care SNF Public Use Files** | [CMS PAC datasets](https://data.cms.gov/provider-summary-by-type-of-service/medicare-post-acute-care-hospice) | Provider and provider/service aggregates for Original Medicare Part A, including clinical mix, use, charges, and payment | CCN/provider number | Facility-level Medicare volume, payment, beneficiary mix, length-of-stay, and case-mix comparisons | Aggregated and privacy-suppressed; cannot reconstruct individual MDS assessments or claims |
| **CMS SNF HCRIS cost reports** | [CMS full HCRIS files](https://www.cms.gov/data-research/statistics-trends-and-reports/cost-reports) and [curated SNF file](https://data.cms.gov/provider-compliance/cost-reports/skilled-nursing-facility-cost-report) | Annual provider cost reports; full HCRIS release currently reaches 2025 and includes submitted/settled status hierarchy | CCN/provider number and report period | Medicare days, charges, costs, settlement, home-office/related-party and bad-debt reporting; federal/state reconciliation | Curated file is only a subset; full raw report requires worksheet/line mapping and report-status control |
| **Medicare Physician & Other Practitioners by Provider and Service** | [CMS dataset](https://data.cms.gov/provider-summary-by-type-of-service/medicare-physician-other-practitioners/medicare-physician-other-practitioners-by-provider-and-service/) | Annual Original Medicare noninstitutional Part B services through 2024 by NPI, HCPCS, and place of service | Rendering/billing NPI; facility association requires NPPES/address and other crosswalks | Identify clinicians and HCPCS services unusually concentrated in nursing-facility places of service | Excludes institutional Part B claims and suppresses cells with fewer than 11 beneficiaries; facility attribution can be ambiguous |
| **CMS health deficiencies and penalties** | [Health Deficiencies](https://data.cms.gov/provider-data/dataset/r5ix-sfxw) and [Penalties](https://data.cms.gov/provider-data/dataset/g6vv-u9sr) | Citation-level and penalty/payment-denial records, generally rolling three years | CCN | Add federal action dates, tags, severity, correction, fines, and denials to the California enforcement history | Rolling window is not a lifetime history; appeals/corrections and ownership periods require alignment |

## Phase 2 — restricted data needed for decisive billing tests

CMS says Research Identifiable Files generally require a research application,
data use agreement, fees, and access through the CCW Virtual Research Data
Center. CMS estimates RIF processing at roughly 3-5 months. See
[CMS Data Available to Researchers](https://www.cms.gov/data-research/cms-data/data-available-researchers).

| Question | Minimum restricted files | Key measures | Why public data is insufficient |
|---|---|---|---|
| **PDPM / MDS assessment patterns** | Long Term Care MDS 3.0 RIF + Original Medicare SNF claims RIF + beneficiary/enrollment file | Assessment timing and changes, case-mix components, diagnoses, covered dates, reimbursement, hospital/SNF transitions | Public PAC files aggregate away assessment-level timing and beneficiary trajectories |
| **Part B respiratory and sensory-integration therapy** | Carrier and, where applicable, outpatient institutional RIFs + SNF/MDS/enrollment linkage | Billing/rendering NPI, HCPCS, place/service dates, units, allowed/payment amounts, diagnoses, repeated beneficiary patterns | The public professional PUF omits institutional lines and suppressed low-volume cells |
| **1135-waiver use** | SNF claim RIF + inpatient claim/MedPAR + enrollment/beneficiary file | SNF stays lacking the ordinary qualifying hospitalization, admission source/timing, payment, payer history, repeat use | Requires beneficiary-level episode construction across hospital and SNF claims |
| **Insurance-enrollment changes / payer conversion** | Master Beneficiary Summary enrollment fields + SNF/Part B claims; possibly additional CMS enrollment records | Medicare Advantage/FFS status over time, entitlement periods, claim timing, Medicaid dual status, payer shifts | Facility totals cannot show whether a specific resident's coverage changed before billing |
| **Bad debt** | Full HCRIS worksheets plus individual cost reports, Medicare Administrative Contractor audit/settlement records, and relevant claim/enrollment support | Claimed bad debt, recovered amounts, cost sharing, write-offs, settlement adjustments, reopened reports | HCRIS totals cannot by themselves establish eligibility, collection effort, or beneficiary-level support |

The [ResDAC SNF claims file description](https://resdac.org/cms-data/files/snf-ffs)
confirms that the RIF contains paid institutional SNF bills, diagnoses,
procedures, admission/discharge dates, reimbursement, and provider number. Its
current availability includes annual files through 2024, quarterly 2025 files,
and monthly 2025-2026 data for VRDC users. The MDS 3.0 record layout is documented
through [ResDAC](https://resdac.org/cms-data/files/mds-30/data-documentation).

## Facility-level analytical design

Use the current 13-facility queue only as an initial prioritization layer. For
every outcome, compare each PACS-linked facility with same-county or market,
similar-bed, investor-owned SNFs and control for:

- report and ownership period;
- certified beds and occupancy;
- Medicare share and dual-eligible share;
- resident acuity/case mix;
- urban/rural status and local wage index;
- facility age and acquisition/ramp period;
- claim suppression and missingness; and
- historical enforcement exposure before and after the PACS ownership date.

Primary outcomes should be expressed per Medicare beneficiary, covered day,
assessment, or resident-day—not raw portfolio totals.

## Acquisition order

1. Download the current and historical CMS ownership, Care Compare, deficiency,
   penalty, chain-performance, PAC SNF, and full HCRIS files.
2. Build a durable `CCN ↔ NPI ↔ HCAI ID ↔ ELMS FACID ↔ enrollment ID` crosswalk
   with effective dates and match confidence.
3. Replicate the existing state matched-peer analysis using federal staffing,
   quality, inspection, and Medicare-use measures.
4. Determine whether public aggregates produce a concentrated facility/period
   signal strong enough to justify a formal RIF research request.
5. If justified, specify the smallest beneficiary years/geography/files needed
   for the PDPM, Part B, and 1135 tests rather than requesting an open-ended
   national claims universe.

## Records requests that do not require beneficiary claims

- **HCAI:** final/audited versions of the 2024 facility disclosures, audit
  adjustments, instructions for Page 10.4 sign conventions, and available
  related-party/home-office workpapers.
- **CMS or Medicare Administrative Contractor:** individual SNF cost reports,
  settlement/reopening status, and releasable audit adjustments. CMS notes that
  individual cost reports may be requested from Medicare Administrative
  Contractors through FOIA.
- **CDPH:** action-level documents and ownership-period histories for the 13
  facility candidates, including appeal and final-payment status.

Do not request beneficiary-identifiable claims through ordinary public-records
channels or imply that an ongoing investigative file must be released. Use the
CMS research-data process for protected claims/MDS analysis and ask agencies for
non-beneficiary provider, cost-report, policy, and audit records.

## Stop/go rule

Advance to restricted claims only if the public phase shows a reproducible,
period-aligned signal tied to a billing mechanism named in an official source.
If public federal measures do not distinguish the PACS-linked facilities after
matching, document that negative result and narrow or stop the billing theory.

