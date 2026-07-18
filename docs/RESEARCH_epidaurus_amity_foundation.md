# Research brief: Epidaurus dba Amity Foundation / Doug Bond

**Status:** anomaly lead / entity deep-dive — **not an accusation**  
**Date:** 2026-07-18 (living doc — append, don’t wipe)  
**Found by:** Claude (NCB flag F-002) → **Grok** (entity + political deep dive F-009)  
**Keep chasing:** yes — see open checklist §10 and `docs/FUTURE_WORK.md`

## Document map (for other agents)

| Artifact | Path |
|---|---|
| **This brief (canonical intelligence)** | `docs/RESEARCH_epidaurus_amity_foundation.md` |
| Findings log | `docs/FINDINGS.md` → **F-002**, **F-009**, **F-010**, **F-011** (circular CDCR/public-official overlap) |
| Reproducible SQL | `analysis/amity_epidaurus_deep_dive.sql` |
| Scratch scripts (optional re-run) | `scripts/_research_amity.py`, `scripts/_research_amity2.py` |
| Active chase backlog | `docs/FUTURE_WORK.md` → “Active entity chase: Amity” |
| AGENTS index | `AGENTS.md` → “Active research threads” |
| **Slide decks (human-facing)** | `docs/presentations/Amity_Circular_Relationships.pptx` (F-011 loops) · `docs/presentations/Amity_Findings_Overview.pptx` (F-002/009/010/011) · rebuild scripts `*.js` same folder |

**Rule:** new facts go **here first**, then a one-paragraph update to F-002/F-009. Do not leave Amity intel only in chat logs.

### Key numbers at a glance (as of 2026-07-18 research)

| Metric | Value | Caveat |
|---|---|---|
| Concurrent CDCR NCB (latest 3 tracks, Mar 2025) | **~$304.7M** amended | Do not sum all 14 rows; track map → `docs/RESEARCH_amity_ncb_track_map.md` **F-019** |
| Naive sum of all NCB amended rows | ~$832M | **Overcount** of amendment chains |
| DHCS campus capital grants (portal) | **~$58.8M** | Vista Ranch + 3801 Broadway |
| Org revenue (990 ~FY2025) | **~$231M** | From ~$16M in 2016 |
| Doug Bond total comp (FY2025 extract) | **~$410k + $42k other** | ProPublica |
| Lobby (2021–22 session, CalMatters) | **~$230k** total; **~$45k** to Mosaic | Multi-year dump still needed |
| SPI state leases as lessor | **0 hits** | Service contracts ≠ state land lease |
| **PAGA settlement (Atkins, 23STCV15168)** | **$850,000** (approved 2025-05) | Wage/hour; ~1,018 employees; not criminal |
| **CA Labor Commissioner (2024-09-03)** | **$27,398** | Wage and hour civil penalty |
| **PREA CCTRP-LA (2024-12-18)** | **41 met / 0 not met** | Clean audit; PDF in `data/raw/research_amity/` |
| **DHCS active SUD licenses (Epidaurus)** | **4 facilities** (Amistad 184, La Entrada 60, Vista 60, + NON) | All future exp dates; no suspend flag in active layer |

### External primary sources (bookmarked)

- ProPublica Nonprofit Explorer EIN **77-0418201**: https://projects.propublica.org/nonprofits/organizations/770418201  
- CDCR Bond bio: https://www.cdcr.ca.gov/the-california-model/doug-bond/  
- Mosaic (lobby firm; Bond testimonial): https://mosaicsol.com/ · **full firm brief:** `docs/RESEARCH_mosaic_solutions.md` (**F-016**)  
- STOP peers / PA map / C560* contracts: `docs/RESEARCH_stop_peers_healthright_westcare.md` (**F-017**, **F-018**); Amity STOP **C5608106** PA5 TOTAL ≈ **$121.9M** (FY18–22/23 B-2) — NCB ~$305M is broader than this single PA  


- CalMatters STOP investigation: https://calmatters.org/justice/2023/07/california-prisoner-rehabilitation-centers/  
- CBS/CalMatters companion: https://www.cbsnews.com/sacramento/news/california-parolee-rehabilitation-investigation/  
- Digital Democracy (Darby Kernan for Amity, 2025-03-13 Senate Budget Sub 5): https://calmatters.digitaldemocracy.org/hearings/258726  
- Amity site: https://www.amityfdn.org/  

---

## 1. Who they are

| Field | Detail |
|---|---|
| **Legal name** | **Epidaurus** (DBA **Amity Foundation**) |
| **EIN** | **77-0418201** |
| **CA corporate #** | C1953746 (cited in BSCC grant proposal) |
| **Type** | 501(c)(3); NTEE F20 (alcohol/drug/substance abuse prevention & treatment) |
| **Tax-exempt since** | Oct 1996 (ProPublica) |
| **HQ / mailing** | Tucson, AZ (PO Box 3043, Tucson 85702; also 10500 E Tanque Verde Rd) |
| **Operations** | Major CA reentry / substance-use / in-prison programs; AZ residential campuses |
| **Public site** | https://www.amityfdn.org/ |
| **990 index** | https://projects.propublica.org/nonprofits/organizations/770418201 |

**Mission (self-description):** inclusion/habilitation of people marginalized by addiction, trauma, criminality, incarceration, poverty, racism, homelessness, violence. Therapeutic-community model; “students” language for clients.

**Scale claim (CDCR bio of Doug Bond):** “dozens of contracts” in CA and AZ; four residential campuses serving **500+** people/day with justice/addiction/homelessness histories; developing **300** permanent housing units and **200+** residential beds; CA services grown from ~2,000 to **35,000+** people/year (typo on CDCR page may say “35,00”).

---

## 2. Leadership & governance

### Doug Bond — President & CEO / board member

- Public bio on **CDCR’s own “California Model”** site: https://www.cdcr.ca.gov/the-california-model/doug-bond/
- Profiled as Steinberg Institute mental-health “champion”
- Formerly incarcerated; Amity markets lived-experience hiring heavily
- **Compensation trajectory (Form 990, ProPublica extracts):**

| Tax year (FY end June) | Role | Cash pay | Other |
|---|---|---:|---:|
| 2018 | CEO/Director | ~$96k | ~$10k |
| 2020 | CEO/Board | ~$203k | ~$15k |
| 2022 | CEO/President/Board | ~$331k | ~$17k |
| 2023 | President/CEO/Board | ~$351k | ~$18k |
| 2024 | President/CEO/Board | ~$366k | ~$20k |
| **2025** | **President/CEO/Board** | **~$410k** | **~$42k** |

Pay roughly **4×** from 2018→2025 as org revenue exploded.

### Family / insider board flags (warrants review, not proof of wrongdoing)

- **Jennifer Sue Bond** — board member (unpaid on 990); same surname as CEO
- **Anna Bond** — listed as Deputy COO on FY2020 990 (~$105k)
- **Robin Rettmer** — longtime officer/board secretary; FY2024 shows **$140k cash + $312,530 “other”** (highly unusual; schedule warrants reading)
- **Rod(ney) Mullen** — former president / president emeritus; FY2023 **$672,609 + $412,630 other**; FY2024 still listed former president **$469,158**

### Other officers (FY2025 extract)

| Name | Role | Comp (approx) |
|---|---|---:|
| David Crawford | CFAO | $322.5k |
| Olga Mellizo | Chief Grants/Contracts/Dev | $240k |
| Wayne Garcia | COO Reentry Projects | $215k |
| Demarcus Carter | SVP People Ops | $180k |
| Valentin Mendoza | VP Info Systems | $180k |
| Carmen Jacinto | COO Community-Based | $176k |

Carmen Jacinto signed Amity’s statement to CBS/CalMatters on STOP oversight (2023).

### Board (public site + 990)

Lisa Hill, Beth Stokes, Antonio Manning, Doug Bond, Alfred Urbina (chair), Susan Champion, Robin Rettmer, Robert Sainz, Jennifer Bond.

**Political/civic adjacency (board, not personal donations found yet):**

- **Robert Sainz** — long **City of Los Angeles** career (Assistant GM, Economic Development; managed large public grant portfolios; LA Youth Opportunity Movement; Commission for Children/Youth/Families). Now President of New Ways to Work. Classic **city workforce/reentry power-broker** network node.
- **Antonio Manning** — board president of **Coalition for Responsible Community Development (CRCD)**; Amity appears as development partner / co-GP vehicle (`Amity Project 5th Street LLC`) on LA affordable-housing bond docs with CRCD.
- Org is tightly networked into **LA Measure H / reentry / workforce** ecosystem (e.g. FY20–21 Measure H SPA 6 contracts list “Epidarurus DBA Amity Foundation” / Doug Bond contacts).

### 990 / audit red flags (ProPublica org page, FY ending June 2025)

- **Reported conflict-of-interest transactions** (Schedule L territory — related-party deals)
- Independent audit noted a **significant deficiency in internal controls** (not a material weakness, but formal finding)

**Action:** pull full FY2024/2025 990 PDFs + Schedule L + related-party property leases if any.

---

## 3. Money: where it comes from (state data we hold)

### A. DGS Non-Competitive Bid approvals — the headline

**All 14 NCB rows** are CDCR → **Epidaurus DBA Amity Foundation**, Non-IT Services.

These are **amendment chains**, not 14 independent $100M awards. Summing every `amended_amount` **double-counts** (~$832M). Honest reading:

| As-of | Approx concurrent contract values (amended) |
|---|---|
| 2019 | Three NCBs ~$5.0–5.6M each (~$16M total) |
| 2021–22 | Growth into ~$8–11M range |
| Apr 2023 | Three large NCBs amended to ~$66.8M / $74.4M / $75.0M |
| Jun 2024 | Same three chains → ~$85.2M / $94.5M / $95.5M |
| **Mar 5, 2025** | **Same three → ~$94.4M + $104.6M + $105.8M ≈ `$304.7M` concurrent no-bid authorization** |

**Growth:** from low-single-digit millions per contract (2019) to **~$100M each** (2025) via successive NCB amendments — all **without competitive rebid** in this file.

Caveats from DATASETS.md: DGS NCB list is **≥$1M**, **DGS-approved only** (excludes CDT); does not show full SOW text.

### B. Historical purchase orders (FY2012–15 SCPRS)

~20 lines; **all Formal Competitive** (not NCB in that era); supplier zip **93257 (Porterville area)**; CDCR substance-abuse / women’s reentry / RMSC housing. Line amounts ~$0.7M–$6.5M. Shows long CDCR relationship **pre-dating** the giant NCB era.

### C. California Grants Portal awards (loaded tables)

| FY | Agency | Project | Amount (as reported) | Geography |
|---|---|---|---|---|
| 2022–23 | Commission on Status of Women & Girls | Returning Home Well Initiative | **$30,000** | LA County |
| 2023–24 | Workforce Development Board | AmityWorks – HIRE – LA County | **$4,759,885** | LA County |
| 2024–25 | BSCC | Returning Home Well: Integrated Reentry Support | **$4,499,999** | LA County |
| 2024–25 | **DHCS** | **Renovation and Expansion of Amity Vista Ranch** | **$31,464,108** | San Diego County |
| 2024–25 | **DHCS** | **Amity 3801 Residential Campus** | **$27,326,041** | LA County |

**Note:** recipient name variants (`Epidaurus`, `Epidaurus dba Amity Foundation`, typo **`Epidaraus`**) — entity-resolution debt.

**Combined DHCS facility capital grants alone ≈ $58.8M** (renovation/expansion of owned/operated campuses).

### D. Federal (USAspending skim)

- Recipient profile **EPIDAURUS**: relatively small federal face value in one API snapshot (~$5.1M historical HHS etc.) — **state CDCR/DHCS is the main money**, not federal grants.

### E. Organization-wide revenue (990 API)

| FY end June | Total revenue | Total expenses | End assets |
|---|---:|---:|---:|
| 2016 | $15.9M | $15.5M | $20.4M |
| 2018 | $21.2M | $21.0M | $21.4M |
| 2020 | $59.3M | $56.7M | $30.5M |
| 2022 | $96.3M | $96.2M | $36.3M |
| 2023 | $115.9M | $114.8M | $63.4M |
| **~2025** | **$231.2M** | **~$232M** | **$76.6M** |

**Revenue ~14× in ~9 years.** Expenses track revenue almost 1:1 (thin margin / pass-through contractor pattern common in STOP-style systems).

---

## 4. What the state pays them *to do* (program map)

### CDCR relationship

1. **In-prison** education / therapeutic communities / SAT (substance abuse treatment) — historical POs + current claims of work “inside every California state prison” (org site).
2. **STOP** (Specialized Treatment for Optimized Programming) — statewide parolee reentry network. CDCR/CBS: STOP is run by **four private prime contractors** overseeing ~200 subcontractors / ~450 sites; Amity is both a **prime-class contractor** (NCB magnitudes) and an **operator of residential sites** (e.g. Broadway/STOP, Amistad).
3. **Residential multi-service / reentry campuses** — Amistad, La Entrada (women, opened ~2021 under CDCR custody to community transition framing), Vista Ranch, etc.
4. **Just in Reach (JIR)** — LA County jail → housing Social Impact Bond / DHS-funded project (Bond bio).

### Other public funders

- **DHCS** — SUD residential licensing + huge BHCIP/BRIP-style **capital renovation** grants (Vista Ranch, 3801 campus)
- **BSCC** — Adult Reentry Grant / Returning Home Well style awards
- **CA Workforce Development Board** — AmityWorks HIRE
- **LA County Measure H / homeless services** — historical SPA contracts
- **AZ** programs (Circle Tree Ranch, etc.) — smaller share of CA-dollar story

---

## 5. Facilities / real estate / state leases

### Known campuses & addresses (public)

| Site | Location | Notes |
|---|---|---|
| **Broadway / STOP** | **3801 S Broadway, Los Angeles 90037** | CDCR STOP map listing; DHCS grant “Amity 3801 Residential Campus” **$27.3M** |
| **Amistad de Los Angeles** | **3745 S Grand Ave, Los Angeles 90007** | Residential TC; DHCS licensed |
| **La Entrada de Los Angeles** | LA (women’s campus; opened Jan 2021) | CDCR custody-to-community framing on org site |
| **Vista Ranch** | ~5-acre campus, **San Diego County area**; opened ~1991 | Parolee men; DHCS **$31.5M** reno/expansion grant |
| **Circle Tree Ranch** | Tucson, AZ (~55 acres; acquired ~1986) | Org cites ownership/improvement capacity |
| Region HQ (jobs/posts) | **21015 Pathfinder Rd Suite 200, Diamond Bar, CA 91765** | Admin |

### State leases (SPI / `dgs_leases`)

**Zero hits** for Amity/Epidaurus as **Lessor_Name**, Agency, or Structure_Name in loaded `dgs_leases` (1,947 SPI leases).

**Interpretation:**

- They do **not** appear as landlords *to* the state in SPI extract.
- They **do** receive massive **service contracts** that *include housing costs for parolees* (state pays Amity; Amity houses people — sometimes via subcontractor homes). That is **not** the same as a below-market **state-owned property lease to Amity**.
- Org’s own BSCC proposal language: “demonstrated capacity… to **own real estate assets**” (Circle Tree etc.) — points to **ownership / private lease**, not free/cheap state land (unverified parcel-by-parcel).

### Market-rate lease comparison

**Cannot complete with current data.** To test “below market”:

1. LA County Assessor / SD County Assessor ownership for 3801 Broadway, 3745 Grand, Vista Ranch APNs  
2. Any ground leases or master leases in full CDCR contract exhibits (Cal eProcure / PRA)  
3. 990 Schedule of real estate / related-party rent (Schedule L / Part VIII rental)  
4. Compare rent expense per bed vs LA/SD SRO and licensed residential SUD comps  

**Gap:** Open FI$Cal vendor payments + full contract PDFs not yet in DB.

---

## 6. Leadership map (beyond Doug Bond)

> Note: prior brief used **Doug Bond** (CEO). User may have meant “Doug” when saying “Paul Bond” — no prominent **Paul Bond** found in Amity leadership or 990s. **Jennifer Bond** is a board member; **Anna Bond** appeared as Deputy COO on FY2020 990.

### Executive / paid leadership

| Person | Role | Why they matter |
|---|---|---|
| **Doug Bond** | President/CEO + board | Face of CA expansion; CDCR “California Model” partner bio; ~$410k+ in FY2025 |
| **Rod (Rodney) Mullen** | Co-founder; longtime President/CEO until ~2018; President Emeritus; large exit packages | Built CDCR TC relationship from late 1980s (R.J. Donovan program); Synanon-era TC lineage (public histories); FY2023 990 shows very large total pay/benefits |
| **Naya Arbiter** | Co-founder; longtime SVP Services & Training | Co-architect of Amity TC model with Mullen |
| **Robin Rettmer** | COO / board secretary; still paid officer | Long tenure; FY2024 “other” compensation spike warrants Schedule L |
| **David Crawford** | CFAO/CFO | Financial control as org scaled past $100M |
| **Olga Mellizo** | Chief of grants/contracts/development | Gatekeeper for grant/contract pipeline |
| **Wayne Garcia** | COO, Reentry Projects | STOP / reentry ops |
| **Carmen Jacinto** | COO, Community-Based | Signed Amity’s 2023 CBS/CalMatters statement on STOP |
| **Demarcus Carter, Valentin Mendoza, etc.** | People ops / IT / residential VPs | Scale management |

### Board (unpaid on 990s) — power network

| Person | Outside role | Overlap with gov / money |
|---|---|---|
| **Alfred Urbina** | Board chair; **Attorney General / senior counsel for Pascua Yaqui Tribe** (AZ); tribal justice figure; UA law alum | **Public-sector legal power in AZ**, not CA CDCR — still high-status political actor |
| **Robert Sainz** | President, New Ways to Work; **~30 years City of Los Angeles** (Asst GM Economic Development; large public grant portfolios; youth opportunity / children commissions) | **Direct former LA economic-development grantmaking apparatus** — workforce/reentry adjacency |
| **Antonio Manning** | **CRCD board president**; former **Bank of America** senior exec (SVP Community Development Banking); LAHSA / HOPE LA housing boards | **Finance + homeless services + housing bond** ecosystem; Amity appears as CRCD housing partner (`Amity Project … LLC` style vehicles) |
| **Beth Stokes** | ED/CEO **Episcopal Community Services of San Francisco**; housing/homelessness leader | Bay Area human-services / homeless-services policy network |
| **Jennifer Sue Bond** | Board | Family of CEO (name match); unpaid |
| **Lisa Hill, Susan Champion** | Board | Lower public footprint in open search |

### Cultural / historical lineage (context, not a crime)

- Public materials and third parties link Amity’s founders (**Rod Mullen / Naya Arbiter**) to **therapeutic community** practice with **Synanon** history (Mullen has spoken as former Synanon member). Reddit/local chatter sometimes weaponizes this; treat as **background**, not proof of present fraud.
- Amity’s **first major CDCR beachhead** was the **R.J. Donovan** in-prison TC (evaluated for decades; OIG/UCLA literature).

---

## 6c. Ownership / personnel overlap with CDCR & public officials (circular relationships)

**Important framing:** Amity is a **501(c)(3) nonprofit** — it does not have private equity “owners” in the corporate sense. What exists is **personnel, board, and advocacy overlap** with people who once ran, oversaw, or bought reentry/corrections services for the state. That can create **circular influence** without any single person “owning” both CDCR and Amity.

**No open finding** of a sitting CDCR secretary or board member holding a formal equity stake *in* Epidaurus. The loop is **roles + money + access**, not dual stock ownership of the department.

### Circular diagram (how the loop works)

```
                    ┌─────────────────────────┐
                    │  CA Legislature / Budget │
                    │  (Sub 5: Corrections)    │
                    └───────────▲─────────────┘
                                │ lobby / testify
                    ┌───────────┴─────────────┐
                    │  Mosaic Solutions        │
                    │  (Cate, D. Kernan,       │
                    │   K. Prizmich Kernan…)   │
                    └───────────▲─────────────┘
                     paid by │         │ ex-CDCR / ex-CSAC careers
                    ┌────────┴─────────┴────────┐
                    │  Amity / HealthRight 360 / │
                    │  WestCare (+ GEO ecosystem)│
                    └───────────▲───────────────┘
                                │ STOP / rehab contracts
                    ┌───────────┴───────────────┐
                    │  CDCR (DRP, STOP, in-prison)│
                    │  + Bond on “CA Model” page │
                    └───────────────────────────┘
```

**Read the circle:** People who **previously set or oversaw CDCR reentry/legislation** later **get paid by Amity** (via Mosaic) to influence **the same budget/policy apparatus** that funds Amity’s CDCR contracts. Separately, **GEO** (another STOP prime) employed/boarded the **Kernan household** while Mosaic (with Kathy Prizmich Kernan) also represents Amity and peer primes — so competitor/co-contractor networks share the same Sacramento shop.

---

### Loop 1 — Mosaic Solutions (strongest CDCR personnel overlap)

| Mosaic partner | Prior public / corrections role | Later private role | Circular link to Amity |
|---|---|---|---|
| **Matthew Cate** | **CA Inspector General** (oversight of CDCR) → **CDCR Secretary** (Schwarzenegger & Brown) → **CSAC** Executive Director | Mosaic partner; specialty includes corrections/reentry procurement | Amity is a **paying Mosaic client**; Cate’s firm lobbies/consults while Amity holds **CDCR NCBs** |
| **Darby Kernan** | **CDCR Assistant Secretary, Office of Legislation** (Brown era) → Chief Consultant, **Senate President Pro Tem** (public safety / mental health / budget) → **CSAC** Senior Leg Rep / Deputy ED (Admin of Justice) | Mosaic partner; appears in **Senate Budget Sub 5 (Corrections)** representing **Amity + HealthRight + WestCare** | **Direct path:** wrote/advised CDCR legislation → now advocates **for** CDCR contractors in the chamber that funds CDCR |
| **Kathy Prizmich Kernan** | **CDCR** (incl. **Deputy Director, Office of Community Partnerships** — reentry partnerships across **all CA prisons**) → **DGS** → other state roles | **VP Partnership Development, GEO Care / GEO** (reentry business development, procurement, government affairs) → Mosaic partner | **She helped run CDCR’s community/reentry partnership apparatus**, then sold reentry for **GEO** (STOP peer), then lobbies for **Amity** (STOP peer). Spouse: **Scott Kernan** |
| **Scott Kernan** (spouse; not a Mosaic partner) | Career CDCR; **CDCR Secretary 2016–Aug 2018** | **GEO Group board director** since Sep 2018 (SEC) | Household tied to **GEO equity/board** while partner lobbies for Amity/peers who **share STOP market** with GEO |
| **Kathleen Mossburg** | Policy/advocacy partner | Mosaic | Supporting cast |

**Sources:** mosaicsol.com staff bios (Cate, Darby Kernan, Kathy Prizmich Kernan); GEO SEC/proxy for Scott Kernan; CalMatters STOP piece (Mosaic clients Amity/HealthRight/WestCare; ~$230k Amity lobby 2021–22); Digital Democracy hearings.

**Procurement expertise callout:** Mosaic’s own site lists **“Government procurement and contracting”** and **“Justice: Corrections, Reentry”** as practice areas — the exact skillset for clients who live on CDCR RFPs/NCBs.

---

### Loop 2 — STOP multi-prime + shared lobby shop

| Entity | Role | Overlap |
|---|---|---|
| **Amity (Epidaurus)** | STOP / reentry prime; CDCR NCBs ~$305M concurrent | Mosaic client |
| **HealthRight 360** | STOP peer | Mosaic client (same hearings as Amity) |
| **WestCare California** | STOP peer | Mosaic client |
| **GEO Reentry** | STOP peer; co-defendant with Amity in Clear & Convincing suit | **Scott Kernan on GEO board**; Kathy Prizmich Kernan was GEO Care BD lead |

**Circularity:** Competitors in the same CDCR program **pool Sacramento representation**. Budget testimony is often **joint** (“representing Amity, HealthRight, and WestCare”). That can look like a **contractor cartel for advocacy** even when contracts are separate — and it sits next to **no-bid amendment growth** on Amity’s side (F-002).

CalMatters (2023): STOP is run by **four private contractors, some with ties to former California prison leaders** — our Mosaic/GEO map is the concrete instance of that sentence.

---

### Loop 3 — Soft institutional capture (not equity ownership)

| Relationship | What it is |
|---|---|
| **Doug Bond on cdcr.ca.gov “California Model”** | CDCR publicly platforms Amity’s CEO as a partner visionary while Amity is a large paid vendor |
| **Media approval clause** | Amity told CBS it needs **CDCR approval** before speaking to media — messaging coordination between payor and payee |
| **Inside CDCR graduations / DRP events** | Routine joint ceremonies reinforce partnership branding |
| **NCB path** | Same department that once employed Mosaic partners now issues **non-competitive** multi-year authorizations to Mosaic’s client |

This is **reputational and access circularity**, not stock ownership.

---

### Loop 4 — LA public-grant / housing network (city & county, not CDCR)

| Person | Public-side power | Amity-side role | Circular pattern |
|---|---|---|---|
| **Robert Sainz** | ~30 years **City of LA** (Asst GM Economic Development; large public grant portfolios; youth/children commissions) | Amity **board**; now New Ways to Work | Career spent **awarding/managing public workforce & youth funds** → now on board of a major **public-funded reentry vendor** that competes for LA/state human-services dollars |
| **Antonio Manning** | **CRCD** board president; LAHSA / HOPE LA; housing finance | Amity **board** | Publicly financed housing deals list **`Amity Project 68th Street LLC`** (and similar vehicles) alongside CRCD entities as **general-partner-class participants** in LAHD/city bond packages — Amity brand in **city-subsidized housing GP structure** while Manning chairs CRCD |
| **Beth Stokes** | SF homeless-services CEO (ECS) | Amity board | Cross-region human-services policy network |

**LA housing example (public docs):** City of LA housing reports reference **Amity Project 68th Street LLC** as a signatory/affiliated party in CRCD-related affordable housing structures — circularity is **developer/GP seat in publicly subsidized deals** + **board overlap**, not CDCR ownership.

---

### Loop 5 — What is *not* established (keep honest)

| Claim | Status |
|---|---|
| Sitting CDCR secretary **owns shares** of Amity | **Not found** (nonprofit) |
| Cate/Kernan **personally own** Epidaurus real estate | **Not found** this pass |
| Lobbying **caused** specific NCB awards | **Not proven** — sequence and access only |
| Sainz **personally steered** a City contract to Amity while at City | **Not proven** — timeline/career adjacency only |
| Illegal revolving-door statute violation | **Not alleged here** — CA has cooling-off rules; compliance not audited this pass |

---

### Timeline sketch (CDCR personnel → vendor side)

| Year (approx) | Event |
|---|---|
| Pre-2011 | Cate = Inspector General overseeing CDCR |
| ~2011–2012 | Cate = CDCR Secretary; realignment era |
| ~2014–2018 | Darby Kernan in Senate Pro Tem / later CSAC; Kathy in CDCR community partnerships then GEO |
| 2016–2018 | **Scott Kernan = CDCR Secretary** |
| 2018 | Kernan retires CDCR → **GEO board**; Bond becomes Amity CEO |
| 2021–22 | Mosaic lobbying for Amity/HealthRight/WestCare (~$230k Amity session total per CalMatters) |
| 2023–25 | Amity NCB amended into ~$100M tracks; Darby Kernan testifies for Amity bloc in Senate corrections budget |
| Ongoing | Bond featured on CDCR “California Model” site |

---

### Why this matters for fraud/waste review (not accusation)

Circular personnel relationships **do not prove illegal contracts**. They **do** justify heightened scrutiny of:

1. **Sole-source / NCB justifications** written while ex-officials sell access (F-002)  
2. **Unit rates** vs other STOP primes who share the same lobby shop  
3. Whether cooling-off / conflict rules were observed for any individual  
4. **LA housing GP LLCs** using Amity branding alongside board members’ other orgs  
5. Appearance that **oversight alumni become vendor advocates** for the same spend streams they once supervised  

---

## 6b. Political ties, lobbying & donations (expanded)

### A. The CDCR revolving-door find (highest value)

**Amity is a paying client of Mosaic Solutions and Advocacy**, a Sacramento lobbying/consulting firm whose partners include:

| Mosaic partner | CDCR / corrections pedigree |
|---|---|
| **Matthew (Matt) Cate** | **Former CDCR Secretary** under Governors Schwarzenegger & Brown; previously **CA Inspector General** overseeing CDCR; later CSAC exec director |
| **Kathy Prizmich Kernan** | Longtime **GEO Care / GEO Group reentry business development** executive; SEC filings have described her as wife of **Scott M. Kernan**, **former CDCR Secretary** (2016–2018) who later sat on **GEO Group’s board** |
| **Darby Kernan** | Longtime Sacramento lobbyist / former legislative staffer; appears in Senate budget hearings **explicitly representing Amity Foundation, HealthRight 360, and WestCare** |
| **Kathleen Mossburg** | Partner (policy/advocacy) |

Sources:

- CalMatters STOP investigation: former Secretary **Cate**’s firm began lobbying for **Amity, HealthRight 360, WestCare** in 2021–22; Amity reported **~$230,000** total lobbying that session with **~$45,000 to Mosaic** ([CalMatters](https://calmatters.org/justice/2023/07/california-prisoner-rehabilitation-centers/)).
- Mosaic homepage testimonial from **Doug Bond, CEO of Amity Foundation** ([mosaicsol.com](https://mosaicsol.com/)).
- Digital Democracy: **Darby Kernan, representing Amity Foundation, Health Right 360, and WestCare** at **Senate Budget Subcommittee No. 5 on Corrections / Public Safety** (Mar 13, 2025); similar advocacy appears Jun 2025 with **Ryan Souza** on behalf of the same trio.

**What this means (careful framing):**

- This is a **classic revolving-door / access** pattern: former CDCR secretaries and GEO reentry executives now **paid to advocate** for the largest reentry contractors in Sacramento budget fights.
- It is **legal lobbying** when registered and disclosed.
- It **does** create an appearance problem when the same contractors also hold **hundreds of millions in no-bid CDCR authorizations**.
- Amity is often **bundled with peer STOP primes** (HealthRight 360, WestCare, GEO in the broader market) in legislative advocacy — coordinated contractor bloc.

**Still need:** full multi-year Cal-Access lobby employer totals (2021–2026), Form 625 payments, and which bills/budget items Mosaic/Amity sought (Power Search + digitaldemocracy.org).

### B. Campaign contributions (individual / PAC)

**This pass did *not* produce a clean table of large personal donations** from Doug Bond, Rod Mullen, Mellizo, Garcia, etc. to:

- CDCR secretaries (they are **appointed**, not elected — they do not raise campaign money as “CDCR candidates”), or  
- specific public-safety chairs (e.g. Assembly Public Safety) in open web search.

**Important structural point:** influence on CDCR often runs through:

1. **Lobbying the Legislature** (budget subcommittees that fund CDCR/BSCC/DRP),  
2. **Administrative relationships** inside CDCR DRP,  
3. **Board / coalition proximity** to elected locals (LA supervisors, etc.),  

…more than “donate to the CDCR Secretary.”

**Recommended next data pull (not yet done in bulk):**

- CA SOS **Power Search** / Cal-Access raw dump for: Bond, Mullen, Arbiter, Rettmer, Crawford, Mellizo, Garcia, Jacinto, Sainz, Manning, Urbina, Stokes  
- Search **employer** “Amity Foundation” / “Epidaurus” as contributor  
- Cross-check donations to: Newsom, public safety budget chairs, LA County supervisors (Barger tour of Amistad noted on social), BSCC-related electeds  

Until that dump is loaded, **do not claim “no donations”** — only “no large, easily web-indexed donation trail found.”

### C. Other political / institutional adjacency

- **CDCR official partnership signaling:** Bond on [cdcr.ca.gov California Model](https://www.cdcr.ca.gov/the-california-model/doug-bond/); frequent InsideCDCR graduation coverage with DRP + Amity.
- **Federal reentry politics:** Amity listed as endorsee/partner with **Rep. Sydney Kamlager-Dove** reentry package (alongside CRCD / LARRP) — **policy alignment**, not a cash trail by itself.
- **LA Supervisor visibility:** social posts of Supervisor **Barger** touring Amistad with Amity.
- **Contract media clause:** Amity told CBS it needs **CDCR approval before media statements** — agency and vendor messaging are coupled.

### D. What we still did **not** find

- Proof of **illegal** campaign coordination or bribery.  
- A single politician who “owns” Amity’s contracts.  
- Amity PAC of its own (not ruled out; needs Cal-Access employer search).

### Why NCB + growth still matters politically

No-bid CDCR human-services sole-source is a **procurement politics** story: preferred vendor lock-in, amendment inflation, weak outcome metrics (CalMatters/CBS), **plus** a lobby shop staffed by **ex-CDCR secretaries and GEO reentry executives**. That combination is the real overlap with “politicians / people involved in CA corrections” — even when personal campaign checks are small or hard to find.

---

## 7. Legal proceedings, accusations & investigations

**Scope of this pass (2026-07-18, Grok):** open-web / court-index / news search for Epidaurus, Amity Foundation, officers/board, and close connectors (Mosaic/Cate/Kernan). **Not** a complete PACER/statewide docket scrape — CA superior-court aggregators (Trellis, UniCourt) show **multiple employment dockets**; full complaints often paywalled. **Update this section** when dockets are pulled.

**Bottom line up front**

| Category | What we found |
|---|---|
| **Criminal charges** vs Amity org / Bond / Mullen / current officers | **None found** in open search |
| **Civil suits** naming Amity/Epidaurus as defendant | **Several** CA employment-side dockets (2020–2026 filings) |
| **Suits where Amity is co-defendant with CDCR/STOP peers** | At least one high-profile subcontractor dispute (**Clear and Convincing, LLC**) |
| **Regulatory / program investigations naming Amity as target of fraud** | **None found** as primary target; Amity sits inside STOP ecosystem that was **investigated journalistically** and where **other** actors were convicted |
| **Leadership personal criminal cases** | **None found** for Doug Bond, Rod Mullen, Naya Arbiter, etc. |
| **Connected persons (ex-CDCR secretaries)** | Routine **official-capacity** prison-conditions suits (Cate/Kernan as defendants while in office) — not Amity-specific fraud cases |

**Framing rule:** a lawsuit filing is an **allegation**, not a finding of liability. Dismissed/dropped cases still belong here if we can document them.

---

### 7.1 Civil litigation & agency wage actions — Amity / Epidaurus as defendant

#### A. Confirmed disposition: PAGA wage settlement (major)

| Field | Detail |
|---|---|
| **Case** | **Darlene Atkins, Olivia Stephanie Aggas, and Phyllis A. Peevy v. Epidaurus d/b/a Amity Foundation** |
| **No.** | **LA Superior 23STCV15168** (Dept 53, Judge Robert B. Broadbelt III) |
| **Filed** | ~**2023-06-29** (civil cover; PAGA period claims on behalf of current/former aggrieved employees) |
| **Plaintiff counsel** | Lavi & Ebrahimian LLP (James Clark declarations on approval motion) |
| **Type** | **Labor Code PAGA** (Private Attorneys General Act) — representative wage-and-hour penalties action (not a class action, but releases PAGA penalties for the covered period) |
| **Settlement gross** | **$850,000** (approved **2025-05-22**) |
| **Court outcome** | Motion for PAGA settlement **granted as modified** (fees reduced via lodestar cross-check) |
| **Allocation (court calc after fee cut)** | Gross $850k → fees **$201,125** (court-cut from requested $283,333) + costs **$19,353** + enhancements **$3,000** + admin **$12,000** → **net ≈ $614,522** of which **75% / ≈ $460,892 to LWDA** and **25% / ≈ $153,631 to aggrieved employees** |
| **Aggrieved employees (CABIA)** | **~1,018** employees in settlement population; ~$29,596 estimated average? (CABIA fields — verify notice) |
| **Process** | Arms-length mediation; investigation by plaintiff counsel; **non-opposition** by Amity on approval motion |
| **Sources** | [rulings.law tentative/order 2025-05-22](https://rulings.law/rulings/judge-robert-b-broadbelt/23stcv15168-2025-05-22.html); [CABIA PAGA lawsuit entry](https://cabia.org/lawsuit/RGFybGVuZSBBdGtpbnMsIGV0IGFsLiB2LiBFcGlkYXVydXMgZGJhIEFtaXR5IEZvdW5kYXRpb24%3D/darlene-atkins-et-al-v-epidaurus-dba-amity-foundation/) |

**Meaning:** This is a **resolved state-law wage enforcement settlement**, not a criminal fraud case. Amity **paid $850k** to resolve alleged **Labor Code / PAGA** violations covering a large employee pool. Settlements are **not admissions of liability** unless the agreement says so — still a concrete, court-approved money transfer.

#### B. Confirmed agency action: CA Labor Commissioner

| Field | Detail |
|---|---|
| **Entity** | Epidaurus a Nonprofit Corporation dba AMITY FOUNDATION |
| **Agency** | **California Labor Commissioner’s Office (CA-LCO)** |
| **Offense** | **Wage and hour violation** (civil agency action) |
| **Penalty** | **$27,398** |
| **Date** | **2024-09-03** |
| **Source** | [Good Jobs First Violation Tracker record](https://violationtracker.goodjobsfirst.org/violation-tracker/ca-epidaurus-a-nonprofit-corporation-dba-am) — underlying data from **cadir.my.site.com** (DIR judgment/citation portal) |
| **Detail status** | **Specific Labor Code sections / worksite / # of workers not published** on Violation Tracker; portal search requires interactive DIR site (not bulk-downloadable this pass). Treat as confirmed **civil wage enforcement**, not criminal. |

Separate from / in addition to the PAGA settlement — agency citation-level enforcement.

#### B2. False friend — do **not** conflate

**Amity In-Home Care Services, Inc.** (DIR news 2025-02-20) was cited **>$2.3M** for caregiver misclassification. That is a **different employer** (home-care staffing), **not** Epidaurus dba Amity Foundation (reentry/SUD). Do not merge into Amity Foundation totals.

#### C. Other dockets (still open or disposition unknown)

| Case / caption (as indexed) | Court / filed (approx) | Type (aggregator label) | Status known so far |
|---|---|---|---|
| **Marylou Hernandez v. Epidaurus d/b/a Amity Foundation, et al.** (+ **Stanford Jackson**) | LA Superior; **complaint ~2026-01-15** (Trellis) | Employment | Trellis complaint snippet references **discrimination or harassment based on gender** (FEHA-style). **Stanford Jackson** appears as co-party/defendant on caption — likely an individual supervisor/manager (confirm). Full PDF paywalled this pass. |
| **Eliezer Andino v. Epidaurus dba Amity Foundation** | LA Superior; ~2021 filings; sanctions practice | Civil vs corp | Contested historically |
| **Sara Agustin v. Amity Foundation, et al.** (+ **Fara Ellis**) | ~2025 filings | Civil / possible wage-hour | **Note:** *Olivia Stephanie Aggas* (not Agustin) is a **named plaintiff in Atkins PAGA**. Separate **Sara Agustin** docket may exist — do not merge names. Ellis may be individual manager. |
| **Amber Davis v. Amity Foundation, et al.** (**26STCV13079**) | LA Superior, Stanley Mosk; **filed ~2026-04-23** | General Employment / Labor | Counsel **Nancy Louise Abrolat** (Abrolat Law — employment firm). **Pending**; complaint text not free this pass. |
| **Christopher Quintana v. Amity Foundation Inc.** (**CVRI2401136**) | Riverside Superior; ~**2024-03-01** | **Wrongful termination** | Counsel **Michael J. Jaurigue**. Disposition **not confirmed** (no free judgment hit). |

**CourtListener / PACER (2026-07-18 pull):** No federal civil fraud docket with Epidaurus as lead defendant. Hits are mostly incidental (e.g. COVID facility references, old unrelated “Amity Foundation” entities, probation conditions). Snapshot: `data/raw/research_amity/courtlistener_hits.json`.

**Not found:** DOJ criminal fraud indictments of Amity; published appellate fraud opinions with Amity as lead defendant.

---

### 7.2 Civil litigation — Amity as co-defendant in STOP contracting dispute

**Clear and Convincing, LLC** (operator of **ABC Recovery Center**, Indio) filed suit after **not being selected** as a CDCR reentry contractor. Defendants publicly reported as including:

- **CDCR**  
- **GEO Reentry Services**  
- **Amity Foundation**  
- **HealthRIGHT 360**  
- **WestCare California**

**Context:** ABC’s then-CEO **Randy Roach** later faced **federal criminal** issues (wire fraud / PPP-related — **Roach/ABC**, not Amity). CalMatters covered Roach’s conviction and the STOP subcontractor ecosystem ([Sept 2023](https://calmatters.org/justice/2023/09/california-rehab-covid-fraud-conviction/)).

**What this is / isn’t**

- **Is:** Amity named as a **prime STOP-side defendant** in a **disappointed-bidder / contracting** dispute.  
- **Is not (on current public reporting):** proof Amity committed fraud; the criminal case tracked **Roach/ABC**, while Amity is a **co-defendant in the civil overlay**.  
- **Worth pulling:** complaint causes of action, demurrers, dismissal/settlement status.

STOP-wide journalism also noted some **subcontractors** (not identified as Amity itself) operated with **suspended licenses / revoked nonprofit status** while in the network — sector red flag for **oversight**, not a charge against Amity.

---

### 7.3 Sector / journalistic investigations (not criminal indictments of Amity)

**CalMatters + CBS Sacramento (2023)** on STOP / parolee rehab:

- ~**$100M/year** class program; **$600M+** over ~decade framing in some rewrites  
- State **did not track** job placement or recidivism for STOP participants adequately  
- Four primes + hundreds of subcontractors; **self-review** patterns  
- Some subcontractors had **suspended licenses / revoked nonprofit status** while paid  
- Related-party property leasing by **some** providers (conflict concern) — **not proven specifically for Amity** in the pieces reviewed  
- Amity COO **Carmen Jacinto** statement: proud of CDCR partnership; **must get CDCR approval before media statements**  
- CDCR used an **Amity housing success story** in its defense response  

**Framing:** investigative journalism + legislative oversight pressure on **CDCR’s STOP program**. Amity is a **major prime** inside that program, not the named fraud defendant in the Roach case.

---

### 7.4 Regulatory / compliance (not “sued,” but oversight surface)

| Item | Notes |
|---|---|
| **PREA audit — CCTRP Los Angeles (Amity)** | **Final report 2024-12-18** (on-site 2024-07-24). Facility: **Custody to Community Transitional Reentry Program (CCTRP) LA**, **2756 James M. Wood Blvd, Los Angeles 90006** (women; capacity 60; pop ~56). Agency: Amity Foundation (primary contact/director **Juana Ochoa**, jochoa@amityfdn.org; Amity address **3745 S Grand Ave**). **Findings: 0 standards exceeded, 41 met, 0 not met** — clean PREA outcome. Archived: `data/raw/research_amity/PREA_CCTRP_LA_Amity_Final_Audit_12.18.24.pdf`. Source: https://www.cdcr.ca.gov/prea/wp-content/uploads/sites/186/2025/06/CCF-CCTRP-LA-Amity-Foundation-Final-PREA-Audit-Report-12.18.24.pdf |
| **CA Labor Commissioner** | **2024-09-03** wage-and-hour civil action, **$27,398** (see §7.1.B). |
| **DHCS residential SUD licensing (active list)** | Snapshot from DHCS licensed/certified SUD facilities GIS export (**2026-07-18**). **All Epidaurus rows show active-style status (Licensed / Certified / Licensed and Certified) with future expiration dates — no “suspended/revoked” flag in this active layer.** Full table: `data/raw/research_amity/dhcs_amity_licenses_snapshot.csv` and parent `dhcs_sud_facilities.csv`. See **§7.4.1** below. **Historical discipline lists still need a separate DHCS “suspended/revoked programs” pull.** |
| **Form 990 independent audit (FY ending June 2025)** | ProPublica: **significant deficiency in internal controls** + **conflict-of-interest transactions**. Audit/governance, not a lawsuit. |
| **No open-web hit** for AG consumer-fraud action, IRS intermediate sanctions case, or DHCS program-integrity takedown **naming Amity as fraud target**. |

#### 7.4.1 DHCS license snapshot (active facilities)

| App # | Legal entity | Facility | Address | Type | Capacity | Lic exp | Population |
|---|---|---|---|---|---|---|---|
| **190259AN** | **EPIDAURUS** | AMITY FOUNDATION–AMISTAD DE LOS ANGELES | 3735 S Grand Ave, LA 90007 (+ 3739, 3745, 3750 Suite B) | Licensed and Certified (RES) | **184** | 2027-05-31 | Men only |
| **190259CN** | **EPIDAURUS** | AMITY FOUNDATION | 3750 S Grand Ave Suite A, LA 90007 | Certified (NON) | 0 | 2027-01-31 | Co-ed |
| **190259FN** | **EPIDAURUS** | **LA ENTRADA** | **2756 James M. Wood Blvd, LA 90006** | Licensed (RES) | **60** | 2027-10-31 | Women only |
| **370059AN** | **EPIDAURUS** | AMITY FOUNDATION OF CALIFORNIA (**Vista Ranch**) | **2260 Watson Way, Vista 92083** | Licensed and Certified (RES) | 60 treat / 68 total | 2026-12-31 | Men only |
| **370244AP** | **AMITY SAN DIEGO LLC** | AMITY SAN DIEGO | 3565 Del Rey St #202–203, San Diego 92109 | Certified (NON) | 0 | 2027-03-31 | Co-ed |

**Notes**

- La Entrada address matches **PREA CCTRP-LA** facility (same building).  
- **Amity San Diego LLC** is a **different legal entity** than Epidaurus (FL area code 561 on phone in GIS — verify ownership linkage; do not auto-merge money totals).  
- Active layer ≠ clean forever; revoked/suspended programs live on a **separate DHCS resource**.

---

### 7.5 Leadership — personal legal exposure (open search)

| Person | Open-search result |
|---|---|
| **Doug Bond** | No criminal charges, civil fraud judgments, or personal defendant hits found. Media is promotional / program-related (including local opposition meetings, e.g. Shasta reentry proposal). Bond’s own history of incarceration is **publicly part of Amity’s story**, not a current case. |
| **Rod Mullen / Naya Arbiter** | No current criminal cases found. Historical Synanon association is cultural/historical commentary, **not a live prosecution of Amity**. |
| **Other officers (Rettmer, Crawford, Mellizo, Garcia, Jacinto)** | No individual criminal/civil headline hits this pass. May appear as **Doe** or named co-defendants in employment suits — **check complaints**. |
| **Barry Lindstrom** (former residential COO / regional director on older 990s) | CourtListener hit: **Barry Andrew Lindstrom and Deborah Ann James**, C.D. Cal. bankruptcy **6:23-bk-15604** (filed ~2023-11-30). **Personal bankruptcy**, not an Amity corporate fraud case — note only for officer timeline. |
| **Jennifer Bond / Anna Bond** | No cases found. |

---

### 7.6 Connected persons — legal history (context only)

| Person / entity | What exists | Relevance to Amity |
|---|---|---|
| **Matthew Cate** (ex-CDCR Secretary; Mosaic partner) | Frequently named **in official capacity** in prison-conditions / parolee suits while Secretary (e.g. *Hazle*, *Mitchell v. Cate*, inmate appeals). Routine for the office. **No open hit** of Cate being charged with steering Amity contracts. | Lobby client relationship is **appearance / revolving-door** issue (F-009), not a proven legal case. |
| **Scott Kernan** (ex-CDCR Secretary; GEO board) / **Kathy Prizmich Kernan** (GEO Care then Mosaic) | Official-capacity CDCR suits; GEO SEC disclosures on related-party employment of spouse. | Same — structural conflict optics for Mosaic’s Amity representation. |
| **GEO Reentry** (STOP peer / co-defendant with Amity in Clear & Convincing matter) | Large private reentry vendor; subject of broader private-prison scrutiny. | Co-litigant / peer, not Amity subsidiary. |
| **Randy Roach / ABC Recovery / Clear and Convincing** | **Federal conviction** related to fraud (PPP / COVID-era — see CalMatters). Civil suit against CDCR + primes. | Adjacent STOP ecosystem; **not Amity’s conviction**. |
| **Robert Sainz / Antonio Manning** | No Amity-fraud suits found; Manning appears in routine housing/finance public roles. | Board network, not defendants in Amity program cases found. |

---

### 7.7 Community / political opposition (accusations in the political sense)

Not lawsuits, but **public accusations / resistance**:

- **City of Duarte** — local coverage of Amity reentry facility proposals drawing resident opposition (2024).  
- **Shasta County** (2025) — supervisors / public debate over Amity-run reentry facility; some online commentary raised Synanon history of founders.  
- These are **siting/politics**, not adjudicated findings of illegal conduct.

---

### 7.8 Explicitly not found (record for future agents)

- Federal **indictment** of Epidaurus/Amity as organization  
- CDCR **debarment** or public **false-claims** action against Amity  
- Published **qui tam** / FCA case with Amity as defendant (search again after PACER)  
- Leadership **arrests** post-Amity employment  
- Final judgment of fraud against Amity in state or federal court (open web)

Absence in open search ≠ absence in sealed/local files. **Next:** LA/Riverside docket PDFs + PACER party search “Epidaurus” + DHCS license discipline lookup.

---

### 7.9 How this should be used in FINDINGS language

> Epidaurus dba Amity Foundation resolved a **PAGA wage action for $850,000** (23STCV15168, court-approved May 2025, ~1,018 aggrieved employees) and paid a separate **CA Labor Commissioner wage-and-hour penalty of $27,398** (Sept 2024). Additional employment dockets remain active or disposition-unknown. A STOP subcontractor sued CDCR and all major primes including Amity after losing a bid; CalMatters/CBS investigated STOP systemwide; 990 auditor noted internal-control deficiency. PREA audit of Amity CCTRP-LA **met all 41 standards**. **No open-source criminal case against the organization or named executives was located.** Settlements are not admissions of criminal fraud; wage cases are labor-law enforcement.

### 7.10 Evidence archive (project files)

| File | What |
|---|---|
| `data/raw/research_amity/PREA_CCTRP_LA_Amity_Final_Audit_12.18.24.pdf` | Full PREA final audit (clean) |
| `data/raw/research_amity/dhcs_sud_facilities.csv` | Full DHCS active SUD facility GIS export |
| `data/raw/research_amity/dhcs_amity_licenses_snapshot.csv` | Amity/Epidaurus rows only |
| `data/raw/research_amity/courtlistener_hits.json` | Raw CourtListener search dump (noisy; filter carefully) |

---


## 8. Rank among state NCB contractors (our DB)

In `contracts_ncb`, Epidaurus/Amity’s **sum of amended_amount across all rows** is among the absolute top of the file (with the double-count caveat). On a **latest concurrent** basis, **~$305M** across three Mar-2025 NCB amendments is **order-of-magnitude dominant** for a single nonprofit vendor.

---

## 9. Innocent explanations to keep on the table

- Explosive growth may track **real expansion** of STOP caseload, COVID early releases, and Newsom reentry investment — not fraud.  
- NCB may be justified under continuous service / only-capable-provider theories (still should be documented in NCB justifications — get the PDFs).  
- High executive pay can track org size (though family board + large “other” compensation still warrants Schedule L read).  
- Facility capital grants can be legitimate BHCIP-style infrastructure.  
- “No SPI lease” may simply mean they buy/lease private property like other nonprofits.

---

## 10. Open investigative checklist (next)

1. **Cal eProcure / PRA** full CDCR contracts behind NCB20243036/37/38 (SOW, unit rates, bed rates, amendment justifications).  
2. **Open FI$Cal** vendor payments to Epidaurus/Amity — cash actually cut, not just authorized.  
3. Full **990 PDF FY23–25**: government grant %, related-party transactions, real estate, Schedule L.  
4. **Assessor** ownership & sales history: 3801 Broadway, 3745 Grand, Vista Ranch APN.  
5. **Cal-Access bulk / Power Search** for all officers + board + “Amity Foundation” / “Epidaurus” as donors.  
6. **Full multi-year lobby employer filings** for Amity + Mosaic payments (2021–2026 sessions); Form 625 issue codes.  
7. Crosswalk **subcontractor list** in STOP PARs for related-party LLCs.  
8. Compare **bed-day rates** in contract exhibits to other STOP primes (GEO etc.).  
9. DHCS **license** status for all CA campuses (active vs discipline).  
10. Entity-resolve grant name typos so awards don’t split in analyses.  
11. Map **which budget items** Darby Kernan / Ryan Souza advocated for in Senate Budget Sub 5 (Item 7, issue 109, etc.).

---

## 11. Findings log status

Logged (do not re-create; update in place):

- **F-002** — NCB concentration + grants/PO/lease snapshot + 990 scale  
- **F-009** — Mosaic / Cate / Kernan lobby revolving-door + Senate budget advocacy  
- **F-010** — Civil dockets, STOP-sector investigations, null criminal result (open search)  
- **F-011** — Circular personnel/advocacy: Mosaic ↔ ex-CDCR ↔ GEO ↔ Amity ↔ LA boards  

---

## Sources (selected)

- Local DB: `contracts_ncb`, `grant_awards_*`, `purchase_orders_2012_2015`, `dgs_leases`  
- ProPublica Nonprofit Explorer EIN 77-0418201  
- CDCR bio: https://www.cdcr.ca.gov/the-california-model/doug-bond/  
- CBS/CalMatters STOP investigation (2023)  
- BSCC ARG proposal PDF (tax ID, corporate #, real-estate capacity claims)  
- Amity Foundation public site / STOP map listings  
- USAspending recipient EPIDAURUS  
