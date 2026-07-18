# Research brief: HealthRight 360 & WestCare California (STOP peers)

**Status:** peer comparison to Amity / Mosaic map — **not an accusation**  
**Date:** 2026-07-18  
**Found by:** Grok  
**Why:** Same Mosaic lobby shop + same STOP market as Amity; compare money scale and NCB footprint  

## Document map

| Artifact | Path |
|---|---|
| This brief | `docs/RESEARCH_stop_peers_healthright_westcare.md` |
| Mosaic firm (shared lobby shop) | `docs/RESEARCH_mosaic_solutions.md` |
| Amity (largest NCB peer) | `docs/RESEARCH_epidaurus_amity_foundation.md` |
| Snapshot output | `analysis/stop_peers_money_snapshot.txt` |
| Findings | **F-016** (Mosaic), **F-017** (peer money map) |

---

## 1. Who they are

### HealthRight 360 (aka HealthRIGHT 360 / Health Right 360)

| Field | Value |
|---|---|
| Legal / 990 name | **Healthright 360** |
| EIN | **94-6129071** |
| HQ | San Francisco, CA |
| Tax-exempt | Since 1966 (501(c)(3)) |
| Business | Large behavioral health / reentry / SUD / healthcare nonprofit; STOP prime for CDCR |
| CEO (recent 990) | Vitka Eisen (~$390k–$407k base + benefits) |
| ProPublica | https://projects.propublica.org/nonprofits/organizations/946129071 |

### WestCare California, Inc.

| Field | Value |
|---|---|
| Legal / 990 name | **Westcare California Inc** |
| EIN | **23-7368450** |
| Filing city | Las Vegas, NV (CA operations; part of WestCare network) |
| Tax-exempt | Since 1974 |
| Business | Substance-use / criminal-justice reentry; STOP Areas 1 & 3 (per org site) |
| ProPublica | https://projects.propublica.org/nonprofits/organizations/237368450 |

Both are **STOP peers** of Amity (and GEO Reentry) per CalMatters (2023) and CDCR STOP program structure.

---

## 2. Org scale (Form 990 — ProPublica API)

| Org | Tax year (approx) | Revenue | Expenses | Assets |
|---|---|---|---|---|
| **HealthRight 360** | 2023 | **~$147.3M** | ~$152.8M | ~$140.8M |
| HealthRight 360 | 2022 | ~$145.8M | ~$145.6M | ~$138.9M |
| HealthRight 360 | 2021 | ~$150.5M | ~$149.2M | ~$142.8M |
| **WestCare California** | 2023 | **~$63.8M** | ~$62.7M | ~$22.3M |
| WestCare California | 2022 | ~$61.2M | ~$60.6M | ~$19.9M |
| WestCare California | 2021 | ~$38.4M | ~$38.1M | ~$18.2M |
| **Epidaurus / Amity** (peer) | 2023 | **~$115.9M** | ~$114.8M | ~$63.4M |
| Amity (later org claims / prior research) | ~2025 | **~$231M** | — | — |

**Read:** HealthRight is a **similar or larger** statewide human-services platform than Amity’s 2023 990; WestCare CA is **smaller** but still tens of millions. All three are large enough that Mosaic lobby fees are a **rounding error** next to contract/grant revenue.

*(What a Form 990 is — see §7 below and user-facing explainer in chat.)*

---

## 3. CDCR NCB footprint (our DuckDB `contracts_ncb`)

**Critical caveat:** The NCB extract shows **large ongoing amendment chains for Amity through Mar 2025**, but **HealthRight / WestCare / GEO stop at mid-2021** in this table. That may mean later work was re-competed, structured outside NCB, or not yet in the open NCB snapshot — **not** that those vendors vanished.

### Latest approval cluster (sum of amended_amount on max `approved_on`)

| Vendor | Latest NCB date in extract | Concurrent-ish amended sum | Notes |
|---|---|---|---|
| **Amity / Epidaurus** | **2025-03-05** | **~$304.7M** (3 tracks) | Clear multi-year NCB growth |
| **HealthRight 360** | 2021-06-30 | **~$4.8M** (1 row that date) | Earlier 2019 multi-track ~$2.6–5.8M each |
| **WestCare** | 2021-06-25 | **~$4.8M** | Earlier 2019 multi-track ~$3.8–5.3M each |
| **GEO Reentry** | 2021-07-02 | **~$4.9M** (1 row) | Multiple 2019–2021 tracks ~$4–11M |

### HealthRight NCB rows (all)

| NCB # | Approved | Orig | Amended |
|---|---|---|---|
| NCB20181130 | 2019-05-25 | $3.64M | $5.16M |
| NCB20181133 | 2019-06-11 | $1.85M | $2.64M |
| NCB20181132 | 2019-06-11 | $4.07M | $5.76M |
| NCB20181131 | 2019-06-11 | $3.17M | $4.43M |
| NCB20201874 | 2021-06-30 | $3.20M | $4.80M |

### WestCare NCB rows (all)

| NCB # | Approved | Orig | Amended |
|---|---|---|---|
| NCB20181148 | 2019-05-25 | $2.82M | $3.76M |
| NCB20181147 | 2019-05-25 | $3.68M | $4.98M |
| NCB20181150 | 2019-06-13 | $3.74M | $5.10M |
| NCB20181151 | 2019-06-13 | $3.37M | $4.55M |
| NCB20181123 | 2019-06-13 | $3.79M | $5.29M |
| NCB20201854 | 2021-06-25 | $3.20M | $4.80M |

**Finding angle:** In **open NCB data**, Amity is the **outlier** that grew from ~$5M-scale 2019 tracks into **~$100M×3 concurrent** authorizations by 2025. Peers’ NCB trails go quiet after 2021 even though they remain STOP primes and keep paying Mosaic. **Warrants:** PRA for post-2021 STOP contracts for HealthRight/WestCare/GEO (competitive awards? different vehicle?).

CalMatters published STOP agreement PDFs (e.g. HealthRight C5608107, WestCare C5608104) with terms **~Jul 2018 – Jun 2025** — so program activity continues even when NCB rows do not.

---

## 4. State grants (`v_grant_awards`)

### HealthRight 360

| FY | Agency | Project (short) | Amount |
|---|---|---|---|
| **2024–25** | **DHCS** | HealthRIGHT 360 **Oxnard** | **~$39.4M** |
| **2024–25** | **DHCS** | HealthRIGHT 360 **Gilroy** | **~$21.5M** |
| 2023–24 | DHCS | HealthRIGHT360 | $800k |
| 2023–24 | DHCS | Pomona women’s residential MAT expansion | $550k |
| 2023–24 | DHCS | SF 815 residential MAT expansion | $550k |
| 2022–23 | DHCS | (untitled rows) | $750k + $400k |
| 2023–24 | HCAI | Song-Brown PA / FNP fellowships | $160k + $80k |

**DHCS capital/campus cluster ~$61M in FY24–25** — same pattern class as Amity’s Vista Ranch + Broadway DHCS grants (~$59M in Amity research).

### WestCare California

| FY | Agency | Project | Amount |
|---|---|---|---|
| **2024–25** | **BSCC** | Bridges to Success | **~$4.49M** |

---

## 5. FI$Cal vendor file (FY25 P10 sample)

Named vendor hits are **tiny** vs authorizations (CDCR largely absent from open vendor files — known coverage hole):

| Vendor string | Amount | Rows |
|---|---|---|
| EPIDAURUS | ~$238k | 5 |
| HEALTHRIGHT 360 | ~$85k | 5 |
| WESTCARE CALIFORNIA INC | ~$56k | 1 |

Do **not** use FI$Cal vendor file as STOP spend totals.

---

## 6. Shared Mosaic lobby spend (Form 625, filer **1443877**)

Source: DuckDB `lobby_payments` + `lobby_disclosure_covers` (latest amend per filing).

### Cumulative fees to Mosaic (from available quarters through ~Q1 2026)

| Client | Fees to Mosaic | Notes |
|---|---|---|
| **Amity Foundation** | **~$240,000** | Steady ~$15k/quarter from mid-2022 |
| **WestCare** (all name variants) | **~$225,000** | Foundation + California Inc. rows |
| **Health Right 360** | **~$222,500** | Starts mid-2022 |

### By calendar year (from quarter start year)

| Year | Amity | HealthRight | WestCare |
|---|---|---|---|
| 2022 | $45,000 | $27,500 | $50,000 |
| 2023 | $60,000 | $55,000 | $60,000 |
| 2024 | $60,000 | $70,000 | $45,000 |
| 2025 | $60,000 | $60,000 | $60,000 |
| 2026 (Q1 only) | $15,000 | $10,000 | $10,000 |

**2022 Amity $45k** matches CalMatters 2021–22 session snapshot exactly.

### What they asked for (issue language — same text for all three often)

Recurring themes on Form 625 activity fields:

- **“LEGISLATURE RE: BUDGET - REENTRY PROGRAMMING”** (2022)  
- **Governor’s Office + CDCR re: re-entry**; **CalAIM / Medi-Cal justice-involved**; DHCS Medi-Cal  
- **Rehabilitation funding**, re-entry programming  
- Bill lists (examples 2025): **AB 247, 248, 255, 261, 309, 339, 348, 492, …; SB 28, 75, 324, 423, 672** — **identical bill lists** filed for Amity, HealthRight, and WestCare in the same quarters  

That is strong evidence of **joint multi-prime advocacy**, not three independent campaigns.

---

## 7. What is a Form 990? (plain English)

See also chat response. Short version for agents:

A **Form 990** is the **annual public tax return** most U.S. nonprofits file with the **IRS**. It is **not** a state lobbying form and **not** a CDCR invoice. It discloses:

- Total **revenue** and **expenses** (org scale)  
- **Officer/key employee pay**  
- Sometimes **largest contractors** (where Mosaic ~$315k “consulting & lobbying” for Amity appeared in secondary scrapes)  
- Related-party transactions, governance  

**Form 625** (California) is different: **lobby firm quarterly report** of fees from each employer and issue codes. We use **both**: 990 = org scale + consulting vendors; 625 = registered lobby dollars + what they lobbied.

---

## 8. Comparison table (at a glance)

| Metric | Amity / Epidaurus | HealthRight 360 | WestCare CA |
|---|---|---|---|
| 990 revenue (2023 API) | ~$116M | ~$147M | ~$64M |
| CDCR NCB latest concurrent (open data) | **~$305M (2025)** | ~$4.8M (2021 last row) | ~$4.8M (2021 last row) |
| Big DHCS capital grants (portal) | ~$59M (prior research) | **~$61M Oxnard+Gilroy** | — |
| BSCC-style grant | ~$4.5M | — | **~$4.5M** |
| Mosaic F625 fees (cumul.) | ~$240k | ~$222.5k | ~$225k |
| Mosaic joint testimony | Yes | Yes | Yes |

**Hypothesis to test:** Amity’s **NCB amendment explosion** is the anomaly among STOP primes; peers may still have large STOP dollars via **non-NCB** vehicles after 2021. PRA + eProcure needed.

---

## 9. STOP geography & primary contracts (2026-07-18 pass)

### Official Program Areas (CDCR stopmap)

| PA | Prime (placement office city) | Source |
|---|---|---|
| **1** | **WestCare** — North Highlands (Sacramento) | [CDCR STOP map](https://www.cdcr.ca.gov/rehabilitation/stop/stopmap/) |
| **2** | **GEO** — Campbell (Santa Clara) | same |
| **3** | **WestCare** — Fresno | same |
| **4** | **GEO** — San Bernardino | same |
| **5** | **Amity Foundation** — 3801 S Broadway, Los Angeles | same |
| **6** | **HealthRight 360** — San Diego | same |

Six areas, **four primes** (WestCare×2, GEO×2, Amity×1, HealthRight×1). Mosaic lobbies the three **nonprofits**; GEO is the **for-profit** peer with the Kernan household board/BD adjacency.

### Master agreement anchors (CalMatters-hosted executed PDFs → `data/raw/research_stop/`)

**Primary Exhibit B-2 totals extracted from PDFs (2026-07-18):**

| Agreement # | Prime | PA | Term on B-2 | Capacity | **TOTAL AGREEMENT AMOUNT (Exhibit B-2)** | Optional FY25/26 |
|---|---|---|---|---|---|---|
| **C5608106** | **Amity** | **5** | Jul 2018 – **Jun 2023** (this PDF only through FY22/23) | — | **$121,915,517.12** | n/a on this amend |
| **C5608107** | **HealthRight 360** | **6** | Jul 2018 – **Jun 2025** | **292** (57 housing-only) | **$80,736,130.43** | **$12,716,326.77** |
| **C5608104** | **WestCare** | **1** | Jul 2018 – **Jun 2025** | **302** (56 housing-only) | **$82,585,310.73** | **$12,973,768.56** |
| **C5607753** | **GEO** | **4** | Jul 2018 – Jun 2025 | **347** (56 housing-only) | **$103,563,685.34** | **$17,385,878.74** |

#### Annual lines (HealthRight PA6 B-2)

| FY | Amount |
|---|---|
| 2018/19 | $12,730,847 |
| 2019/20 | $12,723,713 |
| 2020/21 | $12,737,304 |
| 2021/22 | $9,987,795 |
| 2022/23 | $11,141,518 |
| 2023/24 | $10,707,477 |
| 2024/25 | $10,707,477 |
| **Total 7 yrs** | **$80,736,130** |

#### Annual lines (WestCare PA1 B-2)

| FY | Amount |
|---|---|
| 2018/19 | $13,000,984 |
| 2019/20 | $12,987,995 |
| 2020/21 | $13,017,244 |
| 2021/22 | $10,699,712 |
| 2022/23 | $10,977,141 |
| 2023/24 | $10,951,117 |
| 2024/25 | $10,951,117 |
| **Total 7 yrs** | **$82,585,311** |

#### Annual lines (Amity PA5 B-2 — only 5 years on this PDF)

| FY | Amount |
|---|---|
| 2018/19 | $24,709,543 |
| 2019/20 | $24,336,208 |
| 2020/21 | $24,336,208 |
| 2021/22 | $24,197,349 |
| 2022/23 | $24,336,208 |
| **Total 5 yrs** | **$121,915,517** |

#### Annual lines (GEO PA4 B-2) — extracted 2026-07-18

| FY | Amount |
|---|---|
| 2018/19 | $7,967,164 |
| 2019/20 | $14,513,707 |
| 2020/21 | $14,484,767 |
| 2021/22 | $14,484,767 |
| 2022/23 | $17,316,419 |
| 2023/24 | $17,403,238 |
| 2024/25 | $17,393,623 |
| **Total 7 yrs** | **$103,563,685** |
| Optional 2025/26 | $17,385,879 |

**Peer compare (STOP PA masters only):**

| Prime | PA | Years | Total | ~Later annual |
|---|---|---|---|---|
| **Amity** | 5 | **5** (thru FY22/23 only) | **$121.9M** | **~$24.3M** |
| **GEO** | 4 | 7 | **$103.6M** | **~$17.4M** |
| **WestCare** | 1 | 7 | **$82.6M** | **~$11.0M** |
| **HealthRight** | 6 | 7 | **$80.7M** | **~$10.7M** |

- Amity PA5 is the **highest annual** STOP master in hand (~**$24M/yr**), ahead of GEO PA4 (~**$17M/yr**), then WestCare/HealthRight (~**$11M/yr**).
- Amity’s **5-year** PA5 total already exceeds HealthRight’s or WestCare’s **7-year** single-PA totals; GEO’s 7-year PA4 (**$104M**) is closest in cumulative dollars but still below Amity’s 5-year run-rate.
- Journalism: WestCare **two** contracts ~**$189M** → PA1 **$82.6M** + PA3 (~$106M residual if $189M holds) — PA3 B-2 still open.
- Journalism HealthRight ~**$80M**/7yr **matches** Exhibit B-2 **$80.7M** exactly.
- Program-level (CalMatters): STOP **~$600M+** decade / ~**$100M/yr**.

**Rate sheet samples (Exhibit B-1 — modality day rates, ranges):** HealthRight shows e.g. LSUDD/LSUDT **$100–$300**, outpatient **$25–$200**, RRH **$40–$200**, FOTEP **$120–$300**, RHWH **$40–$125**. WestCare similar bands (detox/residential up to **$400**). Full rate-table compare still open.

### Why NCB went “quiet” for peers after 2021 (refined hypothesis)

1. **STOP dollars live primarily on multi-year C560* agreements** with amendment chains — not every dollar reappears as a new NCB approval row.  
2. **Amity’s open NCB ~$305M concurrent (Mar 2025)** is **much larger** than the **~$122M PA5 STOP total** through FY22/23 → Amity’s CDCR portfolio almost certainly includes **STOP + other DRP vehicles** (CCTRP / in-prison TC / multi-track NCBs), not STOP alone.  
3. Peers still had **active STOP through Jun 2025** on C560* terms even when `contracts_ncb` last shows them in mid-2021.  
4. **Still need:** post-2023 STOP recompete / extension docs (e.g. any C561* RFPs) and full Exhibit B totals for HealthRight/WestCare/GEO from budget pages.

### Expansion / reduction clauses (all SOWs)

CDCR may **expand** capacity/modalities if funding available (amendment) or **reduce** services — i.e. contract value is **not fixed**; utilization-driven. That structure favors amendment growth (and NCB packaging) over clean re-bids.

---

## 10. Open work

| # | Task | Status |
|---|---|---|
| 1 | PRA / eProcure: full Exhibit B totals HealthRight/WestCare/GEO + post-2023 extensions | partial — SOWs archived |
| 2 | Pull full 990 PDFs (contractor schedules for Mosaic line) for all three | open |
| 3 | Unit-rate / bed-day compare if rate tables extracted from Exhibit B | open |
| 4 | STOP area geography | **DONE** (CDCR map) |
| 5 | Map Amity NCB tracks to STOP vs other CDCR programs | open — key for F-002 |

---

## 11. Sources

- DuckDB: `contracts_ncb`, `v_grant_awards`, `lobby_payments`, `lobby_disclosure_covers`, `fiscal_vendor_txn_fy25p10`  
- ProPublica Nonprofit Explorer API (EINs above)  
- CalMatters STOP investigation (2023) + hosted PDFs (C5608106/07/04, C5607753)  
- CDCR STOP + [stopmap](https://www.cdcr.ca.gov/rehabilitation/stop/stopmap/)  
- IJPR/LAist reprints of CalMatters dollar figures  
- `data/raw/research_stop/*`  
- `analysis/stop_peers_money_snapshot.txt`
