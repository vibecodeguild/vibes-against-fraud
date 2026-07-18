// Vibes Against Fraud — Amity / Epidaurus Findings Overview
// Run: node amity_findings_overview.js
const pptxgen = require("pptxgenjs");

const pres = new pptxgen();
pres.defineLayout({ name: "WIDE16x9", width: 13.333, height: 7.5 });
pres.layout = "WIDE16x9";
pres.title = "Amity Foundation / Epidaurus — Findings Overview";
pres.author = "Vibes Against Fraud";

const C = {
  cream: "F5F1EA",
  creamDark: "EBE4D8",
  navy: "0A1628",
  navyDark: "06101F",
  navyMid: "1A2740",
  navyCard: "122033",
  slate: "5A6577",
  slateLite: "8C97A8",
  ice: "C8D2E0",
  ice2: "A8B3C4",
  orange: "C8531A",
  peach: "E89B6A",
  sand: "C9BFAE",
  white: "FFFFFF",
  green: "2D6A4F",
  teal: "2A6F7F",
  gold: "C4A35A",
  redMuted: "9B3A2F",
};

const FH = "Arial";
const FB = "Arial";
const TOTAL = 9;

function bg(s, dark = false) {
  s.background = { color: dark ? C.navyDark : C.cream };
}
function footer(s, page, dark = false) {
  const col = dark ? C.slateLite : C.slate;
  s.addText("VIBES AGAINST FRAUD  ·  FINDINGS OVERVIEW  ·  WARRANTS REVIEW", {
    x: 0.55, y: 7.1, w: 9, h: 0.28,
    fontFace: FB, fontSize: 9, color: col, margin: 0, charSpacing: 1,
  });
  s.addText(`${page}  /  ${TOTAL}`, {
    x: 11.2, y: 7.1, w: 1.6, h: 0.28,
    fontFace: FB, fontSize: 9, color: col, align: "right", margin: 0,
  });
}
function eyebrow(s, num, section, dark = false) {
  s.addText(
    [
      { text: num + "   ", options: { color: dark ? C.slateLite : C.slate, charSpacing: 3 } },
      { text: section, options: { color: C.orange, bold: true, charSpacing: 3 } },
    ],
    { x: 0.55, y: 0.32, w: 11, h: 0.32, fontFace: FH, fontSize: 11, margin: 0 }
  );
  s.addShape(pres.shapes.LINE, {
    x: 0.55, y: 0.72, w: 12.2, h: 0,
    line: { color: dark ? "2A3548" : C.sand, width: 0.75 },
  });
}
function card(s, x, y, w, h, accent) {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
    x, y, w, h,
    fill: { color: C.white },
    rectRadius: 0.08,
    shadow: { type: "outer", color: "000000", blur: 10, offset: 2, angle: 135, opacity: 0.08 },
  });
  if (accent) {
    s.addShape(pres.shapes.RECTANGLE, {
      x, y, w: 0.08, h, fill: { color: accent },
    });
  }
}

// 1 Title
{
  const s = pres.addSlide();
  bg(s, true);
  s.addShape(pres.shapes.RECTANGLE, {
    x: 0, y: 0, w: 0.14, h: 7.5, fill: { color: C.orange },
  });
  s.addText("VIBES AGAINST FRAUD  ·  ENTITY DOSSIER", {
    x: 0.7, y: 1.5, w: 11, h: 0.35,
    fontFace: FH, fontSize: 13, color: C.peach, bold: true, charSpacing: 3, margin: 0,
  });
  s.addText("Epidaurus dba Amity Foundation", {
    x: 0.7, y: 2.1, w: 12, h: 0.7,
    fontFace: FH, fontSize: 36, color: C.white, bold: true, margin: 0,
  });
  s.addText("Findings at a glance — money, lobby, legal, circular access", {
    x: 0.7, y: 2.9, w: 11, h: 0.4,
    fontFace: FB, fontSize: 18, color: C.ice, margin: 0,
  });
  s.addShape(pres.shapes.LINE, {
    x: 0.7, y: 3.5, w: 3.5, h: 0, line: { color: C.orange, width: 2 },
  });

  // Finding chips
  const chips = [
    { id: "F-002", l: "NCB money" },
    { id: "F-009", l: "Revolving door" },
    { id: "F-010", l: "Legal / wage" },
    { id: "F-011", l: "Circular map" },
  ];
  chips.forEach((c, i) => {
    const x = 0.7 + i * 3.0;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x, y: 4.0, w: 2.8, h: 1.1,
      fill: { color: C.navyCard },
      rectRadius: 0.08,
      line: { color: "2A3548", width: 1 },
    });
    s.addText(c.id, {
      x, y: 4.15, w: 2.8, h: 0.35,
      fontFace: FH, fontSize: 14, color: C.peach, bold: true, align: "center", margin: 0,
    });
    s.addText(c.l, {
      x, y: 4.55, w: 2.8, h: 0.35,
      fontFace: FB, fontSize: 14, color: C.ice, align: "center", margin: 0,
    });
  });

  s.addText("July 2026  ·  Anomalies warrant review — not accusations of fraud", {
    x: 0.7, y: 6.5, w: 11, h: 0.3,
    fontFace: FB, fontSize: 12, color: C.slateLite, margin: 0,
  });
}

// 2 Agenda / map of findings
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "01", "DOSSIER MAP");
  footer(s, 2);

  s.addText("Four linked findings, one entity", {
    x: 0.55, y: 0.95, w: 12, h: 0.4,
    fontFace: FH, fontSize: 24, color: C.navy, bold: true, margin: 0,
  });

  const items = [
    { id: "F-002", t: "No-bid concentration", d: "~$305M concurrent CDCR NCB tracks (not $832M naive sum). ~$59M DHCS capital. 990 ~$16M→$231M.", c: C.orange },
    { id: "F-009", t: "Lobby / revolving door", d: "Mosaic clients Amity; partners include ex-CDCR Secretary Cate and Kernan-linked GEO alumni.", c: C.teal },
    { id: "F-010", t: "Legal & compliance", d: "PAGA $850k + LCO $27k; PREA 41/0 clean; 4 active DHCS licenses; no open criminal hit.", c: C.green },
    { id: "F-011", t: "Circular relationships", d: "Roles + money + access loops across CDCR, Mosaic, GEO, STOP peers, and LA boards.", c: C.gold },
  ];
  items.forEach((it, i) => {
    const y = 1.55 + i * 1.2;
    card(s, 0.55, y, 12.2, 1.05, it.c);
    s.addText(it.id, {
      x: 0.85, y: y + 0.3, w: 1.3, h: 0.4,
      fontFace: FH, fontSize: 18, color: it.c, bold: true, margin: 0,
    });
    s.addText(it.t, {
      x: 2.3, y: y + 0.18, w: 9.8, h: 0.3,
      fontFace: FH, fontSize: 16, color: C.navy, bold: true, margin: 0,
    });
    s.addText(it.d, {
      x: 2.3, y: y + 0.52, w: 9.8, h: 0.4,
      fontFace: FB, fontSize: 13, color: C.slate, margin: 0,
    });
  });
}

// 3 F-002 Money deep
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "02", "F-002  ·  NO-BID MONEY");
  footer(s, 3);

  s.addText("Amendment chains, not 14 independent awards", {
    x: 0.55, y: 0.95, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  // Big number
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
    x: 0.55, y: 1.55, w: 4.2, h: 4.8,
    fill: { color: C.navy },
    rectRadius: 0.1,
  });
  s.addText("CONCURRENT", {
    x: 0.85, y: 1.9, w: 3.6, h: 0.3,
    fontFace: FH, fontSize: 12, color: C.peach, bold: true, charSpacing: 2, margin: 0,
  });
  s.addText("~$305M", {
    x: 0.85, y: 2.4, w: 3.6, h: 0.9,
    fontFace: FH, fontSize: 48, color: C.white, bold: true, margin: 0,
  });
  s.addText("CDCR NCB tracks\nas of Mar 2025 cluster", {
    x: 0.85, y: 3.4, w: 3.6, h: 0.7,
    fontFace: FB, fontSize: 15, color: C.ice, margin: 0,
  });
  s.addText("~$94M + $105M + $106M\nfrom ~$5M-scale (2019)", {
    x: 0.85, y: 4.4, w: 3.6, h: 0.8,
    fontFace: FB, fontSize: 14, color: C.ice2, margin: 0,
  });
  s.addText("Naive sum ≈ $832M\n(overcount — don’t use)", {
    x: 0.85, y: 5.4, w: 3.6, h: 0.6,
    fontFace: FB, fontSize: 13, color: C.slateLite, italic: true, margin: 0,
  });

  // Right stack
  const rights = [
    { v: "~$59M", l: "DHCS capital grants", d: "Vista Ranch + 3801 Broadway campus" },
    { v: "~$231M", l: "990 revenue peak", d: "Was ~$16M in 2016 — rapid scale-up" },
    { v: "Zero", l: "SPI state-lease hits as lessor", d: "Facilities appear owned / privately leased" },
    { v: "STOP", l: "Top reentry prime class", d: "Shared market with HealthRight, WestCare, GEO" },
  ];
  rights.forEach((r, i) => {
    const y = 1.55 + i * 1.2;
    card(s, 5.05, y, 7.7, 1.05, C.orange);
    s.addText(r.v, {
      x: 5.35, y: y + 0.25, w: 1.8, h: 0.5,
      fontFace: FH, fontSize: 20, color: C.orange, bold: true, margin: 0,
    });
    s.addText(r.l, {
      x: 7.3, y: y + 0.18, w: 5.1, h: 0.3,
      fontFace: FH, fontSize: 14, color: C.navy, bold: true, margin: 0,
    });
    s.addText(r.d, {
      x: 7.3, y: y + 0.52, w: 5.1, h: 0.35,
      fontFace: FB, fontSize: 12, color: C.slate, margin: 0,
    });
  });
}

// 4 F-009 Lobby
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "03", "F-009  ·  LOBBY / REVOLVING DOOR");
  footer(s, 4);

  s.addText("Mosaic Solutions sits between Amity and Sacramento", {
    x: 0.55, y: 0.95, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  // Three metrics
  [
    { v: "~$230k", l: "Amity lobby total\n2021–22 session" },
    { v: "~$45k", l: "of that to Mosaic\n(CalMatters)" },
    { v: "3 primes", l: "joint testimony\nAmity + HR360 + WestCare" },
  ].forEach((m, i) => {
    const x = 0.55 + i * 4.2;
    card(s, x, 1.55, 4.0, 1.7, C.orange);
    s.addText(m.v, {
      x: x + 0.25, y: 1.75, w: 3.5, h: 0.55,
      fontFace: FH, fontSize: 28, color: C.orange, bold: true, margin: 0,
    });
    s.addText(m.l, {
      x: x + 0.25, y: 2.4, w: 3.5, h: 0.65,
      fontFace: FB, fontSize: 13, color: C.navyMid, margin: 0,
    });
  });

  // Partner row
  s.addText("Key Mosaic partners with CDCR pedigree", {
    x: 0.55, y: 3.55, w: 12, h: 0.35,
    fontFace: FH, fontSize: 14, color: C.navy, bold: true, margin: 0,
  });

  const partners = [
    { n: "Matt Cate", r: "ex-IG + CDCR Secretary" },
    { n: "Darby Kernan", r: "ex-CDCR Asst Sec Legislation" },
    { n: "Kathy P. Kernan", r: "ex-CDCR Community Partnerships → GEO" },
    { n: "Scott Kernan*", r: "ex-CDCR Secretary → GEO board" },
  ];
  partners.forEach((p, i) => {
    const x = 0.55 + i * 3.2;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x, y: 4.1, w: 3.05, h: 1.7,
      fill: { color: C.navy },
      rectRadius: 0.08,
    });
    s.addText(p.n, {
      x: x + 0.15, y: 4.4, w: 2.75, h: 0.4,
      fontFace: FH, fontSize: 14, color: C.white, bold: true, margin: 0, align: "center",
    });
    s.addText(p.r, {
      x: x + 0.15, y: 4.95, w: 2.75, h: 0.55,
      fontFace: FB, fontSize: 12, color: C.ice2, margin: 0, align: "center",
    });
  });
  s.addText("* Spouse of Kathy; not a Mosaic partner. Bond testimonial on mosaicsol.com.", {
    x: 0.55, y: 6.05, w: 12, h: 0.3,
    fontFace: FB, fontSize: 11, color: C.slate, italic: true, margin: 0,
  });
}

// 5 F-010 Legal
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "04", "F-010  ·  LEGAL & COMPLIANCE");
  footer(s, 5);

  s.addText("Civil wage exposure — no open criminal hit on org/execs", {
    x: 0.55, y: 0.95, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  // Two columns
  card(s, 0.55, 1.55, 6.0, 4.8, C.redMuted);
  s.addText("ENFORCEMENT / CIVIL", {
    x: 0.85, y: 1.8, w: 5.4, h: 0.3,
    fontFace: FH, fontSize: 12, color: C.orange, bold: true, charSpacing: 1, margin: 0,
  });
  const enfs = [
    { h: "PAGA $850,000", b: "Atkins et al. v. Epidaurus — LA Super. 23STCV15168; court approved 2025-05-22; ~1,018 employees; wage/Labor Code (not program fraud)." },
    { h: "LCO $27,398", b: "CA Labor Commissioner civil wage-and-hour action (2024-09-03); Violation Tracker." },
    { h: "Employment dockets", b: "Quintana (wrongful term.); Davis; Hernandez (gender discr. language); others — dispositions incomplete." },
    { h: "STOP-adjacent suit", b: "Clear & Convincing / Roach sued CDCR + primes incl. Amity; Roach later federally convicted (not Amity)." },
  ];
  enfs.forEach((e, i) => {
    const y = 2.25 + i * 0.95;
    s.addText(e.h, {
      x: 0.85, y, w: 5.4, h: 0.25,
      fontFace: FH, fontSize: 13, color: C.navy, bold: true, margin: 0,
    });
    s.addText(e.b, {
      x: 0.85, y: y + 0.28, w: 5.4, h: 0.6,
      fontFace: FB, fontSize: 11, color: C.slate, margin: 0,
    });
  });

  card(s, 6.8, 1.55, 6.0, 4.8, C.green);
  s.addText("CLEAN / NULL / CAVEATS", {
    x: 7.1, y: 1.8, w: 5.4, h: 0.3,
    fontFace: FH, fontSize: 12, color: C.green, bold: true, charSpacing: 1, margin: 0,
  });
  const cleans = [
    { h: "PREA audit clean", b: "CCTRP-LA / La Entrada final audit 2024-12-18: 41 standards met, 0 not met." },
    { h: "4 Epidaurus DHCS licenses active", b: "Amistad, Grand Ave, La Entrada, Vista Ranch — future expiration dates; no suspended flag in active layer." },
    { h: "No open criminal hit", b: "Bond / org: null indictment in open-web + CourtListener federal search (this pass)." },
    { h: "False friend", b: "DIR “Amity In-Home Care” $2.3M case is a different company — not Epidaurus." },
  ];
  cleans.forEach((e, i) => {
    const y = 2.25 + i * 0.95;
    s.addText(e.h, {
      x: 7.1, y, w: 5.4, h: 0.25,
      fontFace: FH, fontSize: 13, color: C.navy, bold: true, margin: 0,
    });
    s.addText(e.b, {
      x: 7.1, y: y + 0.28, w: 5.4, h: 0.6,
      fontFace: FB, fontSize: 11, color: C.slate, margin: 0,
    });
  });
}

// 6 F-011 mini circular
{
  const s = pres.addSlide();
  bg(s, true);
  eyebrow(s, "05", "F-011  ·  CIRCULAR MAP (SUMMARY)", true);
  footer(s, 6, true);

  s.addText("Four loops of personnel / advocacy overlap", {
    x: 0.55, y: 0.95, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.white, bold: true, margin: 0,
  });

  const loops = [
    { n: "1", t: "Mosaic × ex-CDCR", d: "Cate, Darby Kernan, Kathy Prizmich Kernan — paid by Amity to influence the apparatus that funds Amity." },
    { n: "2", t: "STOP multi-prime", d: "Amity + HealthRight + WestCare share Mosaic; GEO household via Kernans." },
    { n: "3", t: "Soft capture", d: "Bond on CDCR California Model page; media-approval norms; NCB path." },
    { n: "4", t: "LA boards / GPs", d: "Sainz (ex-City grant manager) & Manning (CRCD) on Amity board; Project LLC vehicles." },
  ];
  loops.forEach((l, i) => {
    const col = i % 2;
    const row = Math.floor(i / 2);
    const x = 0.55 + col * 6.4;
    const y = 1.6 + row * 2.3;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x, y, w: 6.15, h: 2.1,
      fill: { color: C.navyCard },
      rectRadius: 0.1,
      line: { color: "2A3548", width: 1 },
    });
    s.addShape(pres.shapes.OVAL, {
      x: x + 0.3, y: y + 0.35, w: 0.55, h: 0.55,
      fill: { color: C.orange },
    });
    s.addText(l.n, {
      x: x + 0.3, y: y + 0.4, w: 0.55, h: 0.45,
      fontFace: FH, fontSize: 18, color: C.white, bold: true, align: "center", margin: 0,
    });
    s.addText(l.t, {
      x: x + 1.05, y: y + 0.4, w: 4.7, h: 0.45,
      fontFace: FH, fontSize: 18, color: C.white, bold: true, margin: 0,
    });
    s.addText(l.d, {
      x: x + 0.3, y: y + 1.15, w: 5.5, h: 0.7,
      fontFace: FB, fontSize: 14, color: C.ice2, margin: 0,
    });
  });
}

// 7 Innocent explanations
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "06", "ALTERNATIVE EXPLANATIONS");
  footer(s, 7);

  s.addText("Innocent readings we keep on the table", {
    x: 0.55, y: 0.95, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  const alts = [
    { t: "Specialized sole-source", d: "In-prison TC / STOP services may have few qualified primes; NCB growth can track caseload / early release volume." },
    { t: "Legal lobbying is normal", d: "Human-services nonprofits routinely hire Sacramento firms; joint STOP advocacy can be efficiency, not collusion." },
    { t: "Post-public-service careers", d: "Experts leaving CDCR for consulting is common; cooling-off rules may have been followed (not yet audited)." },
    { t: "Board expertise recruitment", d: "Nonprofits recruit civic leaders (Sainz, Manning) for governance skill — not proof of steered awards." },
    { t: "Wage cases ≠ program fraud", d: "PAGA / LCO settle wage claims; they do not adjudicate contract fraud or kickbacks." },
    { t: "PREA + active licenses", d: "Clean PREA audit and active DHCS licenses cut against “shutdown facility” narratives for those sites/periods." },
  ];
  alts.forEach((a, i) => {
    const col = i % 3;
    const row = Math.floor(i / 3);
    const x = 0.55 + col * 4.2;
    const y = 1.55 + row * 2.5;
    card(s, x, y, 4.0, 2.25, C.teal);
    s.addText(a.t, {
      x: x + 0.25, y: y + 0.3, w: 3.5, h: 0.45,
      fontFace: FH, fontSize: 15, color: C.navy, bold: true, margin: 0,
    });
    s.addText(a.d, {
      x: x + 0.25, y: y + 0.9, w: 3.5, h: 1.1,
      fontFace: FB, fontSize: 13, color: C.slate, margin: 0,
    });
  });
}

// 8 Open work
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "07", "OPEN WORK");
  footer(s, 8);

  s.addText("What still needs to be chased", {
    x: 0.55, y: 0.95, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  const work = [
    { pri: "P1", t: "Multi-year Form 625", d: "Amity employer + Mosaic payments 2021–2026; issue codes for bills/budget items." },
    { pri: "P1", t: "Cooling-off timelines", d: "Cate / Darby / Kathy exit dates vs first paid Amity advocacy." },
    { pri: "P1", t: "NCB PRAs", d: "FI$Cal / eProcure justifications for the three ~$100M tracks." },
    { pri: "P2", t: "Amity Project LLCs", d: "SOS bizfile map of * Street entities + LAHD packages." },
    { pri: "P2", t: "Odyssey complaint PDFs", d: "Hernandez / Davis / Quintana full pleadings." },
    { pri: "P2", t: "DIR LCO line items", d: "Interactive cadir portal for the $27,398 action." },
    { pri: "P3", t: "DHCS discipline history", d: "Suspended/revoked list cross-check beyond active licenses." },
    { pri: "P3", t: "Assessor ownership", d: "3801 Broadway, 3745 Grand, Vista Ranch APNs." },
    { pri: "P3", t: "Unit-rate peer compare", d: "Amity vs HealthRight vs WestCare vs GEO on STOP." },
  ];
  work.forEach((w, i) => {
    const col = i % 3;
    const row = Math.floor(i / 3);
    const x = 0.55 + col * 4.2;
    const y = 1.5 + row * 1.7;
    card(s, x, y, 4.0, 1.5, w.pri === "P1" ? C.orange : w.pri === "P2" ? C.gold : C.slate);
    s.addText(w.pri, {
      x: x + 0.2, y: y + 0.2, w: 0.7, h: 0.3,
      fontFace: FH, fontSize: 12, color: C.orange, bold: true, margin: 0,
    });
    s.addText(w.t, {
      x: x + 0.9, y: y + 0.2, w: 2.9, h: 0.3,
      fontFace: FH, fontSize: 13, color: C.navy, bold: true, margin: 0,
    });
    s.addText(w.d, {
      x: x + 0.2, y: y + 0.65, w: 3.55, h: 0.65,
      fontFace: FB, fontSize: 12, color: C.slate, margin: 0,
    });
  });
}

// 9 Close
{
  const s = pres.addSlide();
  bg(s, true);
  s.addShape(pres.shapes.RECTANGLE, {
    x: 0, y: 0, w: 0.14, h: 7.5, fill: { color: C.orange },
  });
  s.addText("BOTTOM LINE", {
    x: 0.7, y: 1.6, w: 11, h: 0.35,
    fontFace: FH, fontSize: 13, color: C.peach, bold: true, charSpacing: 3, margin: 0,
  });
  s.addText("A top CDCR no-bid reentry vendor\nsits inside a dense revolving-door web.", {
    x: 0.7, y: 2.15, w: 11.5, h: 1.3,
    fontFace: FH, fontSize: 28, color: C.white, bold: true, margin: 0,
  });
  s.addText(
    "That pattern warrants conflict, cooling-off, sole-source, and unit-rate review.\nIt is not, on current evidence, a finding of illegal ownership or criminal fraud.",
    {
      x: 0.7, y: 3.7, w: 11.5, h: 0.9,
      fontFace: FB, fontSize: 16, color: C.ice2, margin: 0,
    }
  );
  s.addShape(pres.shapes.LINE, {
    x: 0.7, y: 4.9, w: 3, h: 0, line: { color: C.orange, width: 2 },
  });
  s.addText(
    "Canonical brief: docs/RESEARCH_epidaurus_amity_foundation.md\nCircular deep-dive deck: Amity_Circular_Relationships.pptx\nReproduce SQL: analysis/amity_epidaurus_deep_dive.sql",
    {
      x: 0.7, y: 5.2, w: 11.5, h: 1.0,
      fontFace: FB, fontSize: 13, color: C.slateLite, margin: 0,
    }
  );
}

pres.writeFile({
  fileName: "C:/Collabs/vibes-against-fraud/docs/presentations/Amity_Findings_Overview.pptx",
}).then(() => console.log("Wrote Amity_Findings_Overview.pptx"));
