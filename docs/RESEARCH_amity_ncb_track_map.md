# Research brief: Amity NCB track map (STOP vs other CDCR)

**Status:** structural map of authorization chains — **not an accusation**  
**Date:** 2026-07-18  
**Found by:** Grok  
**Reproduce:** `scripts/_amity_ncb_track_map.py` → `analysis/amity_ncb_track_map.txt`  
**Related:** F-002, F-018 · Amity research §3 · STOP peers brief  

---

## 1. The question

Amity STOP **PA5 Exhibit B-2** shows **~$121.9M** total for **5 years** (~**$24.3M/yr**).  
Open NCB data shows **~$304.7M concurrent** as of **2025-03-05** (three tracks).  

**How do those relate? What are the three tracks?**

NCB rows have **no program title** in our extract — only number, dates, amounts, “Non-IT Services.” Mapping is therefore **structural + external program inventory**, not SOW-proven.

---

## 2. Amendment chains (linked by orig ≈ prior amd)

| Track | NCB chain | First original | Latest amended | Span | Growth |
|---|---|---|---|---|---|
| **A (big)** | NCB20222533 → 20232885 → **20243038** | $72.34M (2023-04-13) | **$105.75M** (2025-03-05) | 22 mo | 1.5× |
| **B (big)** | NCB20222537 → 20232886 → **20243036** | $72.27M (2023-04-13) | **$104.59M** (2025-03-05) | 22 mo | 1.4× |
| **C (big)** | NCB20222536 → 20232887 → **20243037** | $63.74M (2023-04-13) | **$94.37M** (2025-03-05) | 22 mo | 1.5× |
| D (mid) | NCB20201886 → 20212249 | $6.62M (2021-06-30) | $11.07M (2022-07-01) | 12 mo | 1.7× — **no later amend** |
| E–G (early) | NCB20181099, 20181101, 20181103 | ~$3.6–3.9M (2019) | ~$5.0–5.6M (2019) | single | ~1.4× — **no later amend** |

### Concurrent authorization (correct reading)

**Only the Mar 2025 tips of tracks A+B+C:**

| NCB # | Amended amount |
|---|---|
| NCB20243038 | $105,752,464 |
| NCB20243036 | $104,594,678 |
| NCB20243037 | $94,374,542 |
| **Sum** | **$304,721,683** |

Do **not** add 2019 or 2021 tips into concurrent — they are not in the latest cluster and look **superseded or closed**.

Naive sum of all 14 `amended_amount` rows ≈ **$832M** (overcount).

---

## 3. Timeline vs STOP PA5

```
2019 mid     Three ~$5M NCB tips          ← peer-scale (HealthRight/WestCare/GEO also ~$5M then)
2021 mid     + one ~$9M tip                ← still peer-scale world
2022-07      Mid track to ~$11M            ← last small-chain amend
2023-04-13   THREE NEW ~$64–72M originals  ← DISCONTINUITY (not linked from old chains)
2023-06      STOP PA5 B-2 window ends      ← $122M cumulative on C5608106 for FY18–22/23
2024-06      Each big track +~$18–20M
2025-03      Each big track +~$9–10M  → concurrent ~$305M
```

### Snapshot sums (chain tips only — includes stale tips if still “open” in table)

| Milestone | Tips counted | Sum amended | Notes |
|---|---|---|---|
| End FY18/19 | 3 early | ~$16M | Matches peer NCB world |
| Mid-2021 | 4 | ~$25M | Still same order as peers |
| Jun 2023 | 7 (3 big + 4 old) | ~$243M if all counted | Big tracks dominate; old tips likely stale |
| Mar 2025 concurrent | **3 big only** | **~$305M** | Correct concurrent reading |

---

## 4. Compare to STOP PA5 money

| Metric | Value |
|---|---|
| STOP PA5 TOTAL (B-2, 5 yrs) | **$121,915,517** |
| STOP PA5 avg annual | **~$24.38M** |
| NCB concurrent (3 tracks) | **~$304.7M** |
| Concurrent / PA5 total | **~2.5×** |
| Concurrent / PA5 annual | **~12.5 years** of PA5-scale spend |

### Arithmetic hypothesis (testable, not proven)

Each big track’s **April 2023 original** was ~**$64–72M**.  
At PA5-scale **~$24M/year**, that is roughly **2.5–3 years** of authorization in one not-to-exceed.

So **one** big track ≈ multi-year package the size of **STOP PA5 continued** for ~3 years.  
**Three** concurrent tracks ≈ **three separate multi-year packages** at that scale — **or** one STOP multi-year plus two other DRP lines of similar magnitude.

That would explain **$305M concurrent ≈ 3 × (~$24M/yr × ~4 yr effective)** without requiring a single contract of $300M.

---

## 5. What else Amity runs for CDCR (external inventory)

These are **confirmed program roles**, not yet tied to specific NCB numbers:

| Program | What it is | Amity evidence |
|---|---|---|
| **STOP PA5** | Parole reentry prime for LA region | CDCR stopmap; **C5608106**; B-2 **$121.9M** / 5 yrs |
| **CCTRP-LA** | Custody to Community Transitional Reentry (women) | PREA audit 2024-12-18 clean; **2756 James M. Wood / La Entrada**; DHCS license |
| **MCRP LA2** | Male Community Reentry Program | CDCR PREA list: “CCF MCRP LA2 – Amity Foundation”; Amistad campus |
| **FCRP LA** | Female Community Reentry (listed under Amity on PREA index) | CDCR PREA “CCF FCRP Los Angeles – Amity Foundation” (same report family as CCTRP) |
| **DHCS capital** | Residential campus builds | **$27.3M** “Amity 3801 Residential Campus” + prior Vista Ranch-class grants |
| **BSCC / workforce** | Reentry support / hire | ~$4.5M Returning Home Well; ~$4.8M AmityWorks HIRE |

**Peers also run non-STOP community confinement:** e.g. HealthRight MCRP LA1; WestCare CCTRP San Diego/Stockton; GEO MCRP LA3 — so multi-program CDCR portfolios are **sector-normal**, not unique to Amity. What is unique in **open NCB data** is the **size and continuing amendment** of Amity’s three 2023-origin tracks.

---

## 6. Working map (confidence tiers)

| Claim | Confidence | Basis |
|---|---|---|
| Concurrent NCB = **three tracks** A+B+C ≈ **$305M** | **High** | Chain math + Mar 2025 cluster |
| 2019/2021 small NCBs are **not** part of concurrent $305M | **High** | Not in latest cluster; no 2023+ amends |
| Big tracks **begin as new large originals in Apr 2023** (not gradual growth from $5M) | **High** | orig $64–72M with no prior-chain match |
| At least **one** track packages **STOP PA5 multi-year** authority | **Medium** | Scale match (~$24M/yr × multi-year); C5608106 exists; NCB timing after B-2 window |
| Other track(s) package **CCTRP / MCRP / FCRP** residential | **Medium** | Confirmed Amity CDCR facilities; need SOW |
| $305M = **three multi-year not-to-exceeds** at PA5-like annual scale | **Medium** | Arithmetic fit; unproven |
| Specific NCB# → specific program name | **Low** | **Requires PRA / eProcure SOW** for NCB20243036/37/38 |

---

## 7. Why peers’ NCB “disappeared” after 2021

| Factor | Amity | HealthRight / WestCare / GEO |
|---|---|---|
| 2019 NCB scale | ~$5M × 3 | ~$5M multi-track |
| Mid-2021 NCB | still ~$5–11M | last open NCB rows ~$5M |
| Apr 2023 | **three ~$70M new NCB originals** | **no new NCB rows in our extract** |
| STOP C560* still active | yes (PA5) | yes through **Jun 2025** on PA6/PA1/PA4 |
| Exhibit B STOP total | **$122M / 5 yrs** (~$24M/yr) | HR **$81M**/7yr; WC PA1 **$83M**/7yr; GEO PA4 **$104M**/7yr (~$17M/yr) |

**Conclusion:** Peers kept STOP via **C560\* agreement amendments** that may **not** reappear as NCB approval rows. Amity **additionally** (or instead) shows **large NCB re-authorizations** starting 2023. Whether that is accounting path difference or real dollar expansion needs SOWs + cash payments.

---

## 8. Open work (priority)

| # | Task | Why |
|---|---|---|
| 1 | **PRA / eProcure** SOW for **NCB20243036, 20243037, 20243038** | Name the three programs |
| 2 | Same for **NCB20222533/536/537** (Apr 2023 origins) | See initial justification |
| 3 | Crosswalk **C5608106** amendments post-Jun 2023 to NCB numbers | STOP vs NCB dual path |
| 4 | Dollar values for Amity **CCTRP / MCRP / FCRP** contracts | Residual after STOP |
| 5 | GEO PA4 + WestCare PA3 Exhibit B-2 totals | Full peer STOP dollar map |

---

## 9. Sources

- DuckDB `contracts_ncb`  
- `scripts/_amity_ncb_track_map.py` / `analysis/amity_ncb_track_map.txt`  
- STOP PA5 B-2: `data/raw/research_stop/amity_stop_c5608106_amend1.pdf`  
- CDCR PREA contracted facilities list  
- CDCR stopmap · Amity facility pages (La Entrada, Amistad, Broadway)  
