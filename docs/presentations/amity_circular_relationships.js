// Vibes Against Fraud — Amity / CDCR Circular Relationships
// Editorial research brief deck. Run: node amity_circular_relationships.js
const pptxgen = require("pptxgenjs");

const pres = new pptxgen();
pres.defineLayout({ name: "WIDE16x9", width: 13.333, height: 7.5 });
pres.layout = "WIDE16x9";
pres.title = "Circular Relationships — Amity, Mosaic, CDCR & Public Officials";
pres.author = "Vibes Against Fraud";
pres.subject = "F-011 research visualization — anomalies warrant review, not accusations";

// Palette — investigative editorial (cream / navy / burnt orange)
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
  redMuted: "9B3A2F",
  gold: "C4A35A",
  teal: "2A6F7F",
};

const FH = "Arial";
const FB = "Arial";

function bg(s, dark = false) {
  s.background = { color: dark ? C.navyDark : C.cream };
}

function footer(s, page, total, dark = false) {
  const col = dark ? C.slateLite : C.slate;
  s.addText("VIBES AGAINST FRAUD  ·  RESEARCH BRIEF  ·  NOT AN ACCUSATION", {
    x: 0.55, y: 7.1, w: 8.5, h: 0.28,
    fontFace: FB, fontSize: 9, color: col, margin: 0, charSpacing: 1,
  });
  s.addText(`${page}  /  ${total}`, {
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
    { x: 0.55, y: 0.32, w: 10, h: 0.32, fontFace: FH, fontSize: 11, margin: 0 }
  );
  s.addShape(pres.shapes.LINE, {
    x: 0.55, y: 0.72, w: 12.2, h: 0,
    line: { color: dark ? "2A3548" : C.sand, width: 0.75 },
  });
}

function card(s, x, y, w, h, opts = {}) {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
    x, y, w, h,
    fill: { color: opts.fill || C.white },
    rectRadius: opts.radius ?? 0.08,
    shadow: opts.shadow === false ? undefined : {
      type: "outer", color: "000000", blur: 10, offset: 2, angle: 135, opacity: 0.08,
    },
  });
  if (opts.accent) {
    s.addShape(pres.shapes.RECTANGLE, {
      x, y, w: 0.08, h,
      fill: { color: opts.accent },
    });
  }
}

const TOTAL = 12;

// =========================================================
// 1 — Title
// =========================================================
{
  const s = pres.addSlide();
  bg(s, true);

  // Left accent bar
  s.addShape(pres.shapes.RECTANGLE, {
    x: 0, y: 0, w: 0.14, h: 7.5, fill: { color: C.orange },
  });

  s.addText("VIBES AGAINST FRAUD  ·  ENTITY INTELLIGENCE", {
    x: 0.7, y: 1.4, w: 11, h: 0.35,
    fontFace: FH, fontSize: 13, color: C.peach, bold: true, charSpacing: 3, margin: 0,
  });

  s.addText("Circular Relationships", {
    x: 0.7, y: 2.0, w: 11.5, h: 0.75,
    fontFace: FH, fontSize: 42, color: C.white, bold: true, margin: 0,
  });

  s.addText(
    [
      { text: "Amity Foundation  ·  Mosaic Solutions  ·  ", options: { color: C.ice } },
      { text: "ex-CDCR leadership", options: { color: C.peach, italic: true } },
      { text: "  ·  GEO  ·  LA boards", options: { color: C.ice } },
    ],
    { x: 0.7, y: 2.85, w: 11.5, h: 0.45, fontFace: FB, fontSize: 18, margin: 0 }
  );

  s.addShape(pres.shapes.LINE, {
    x: 0.7, y: 3.55, w: 4.5, h: 0,
    line: { color: C.orange, width: 2 },
  });

  s.addText(
    "How people who once ran California’s prison system later get paid to\ninfluence the budget and contracts that fund the same reentry market.",
    {
      x: 0.7, y: 3.85, w: 10, h: 0.8,
      fontFace: FB, fontSize: 15, color: C.ice2, margin: 0,
    }
  );

  s.addText("Findings F-002  ·  F-009  ·  F-011   |   Data vintage July 2026   |   Anomalies warrant review — not proof of fraud", {
    x: 0.7, y: 6.5, w: 11.5, h: 0.35,
    fontFace: FB, fontSize: 11, color: C.slateLite, margin: 0,
  });
}

// =========================================================
// 2 — Framing
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "01", "HOW TO READ THIS");
  footer(s, 2, TOTAL);

  s.addText("This is not equity ownership of CDCR.", {
    x: 0.55, y: 1.0, w: 12, h: 0.5,
    fontFace: FH, fontSize: 26, color: C.navy, bold: true, margin: 0,
  });

  s.addText(
    "Amity (Epidaurus) is a 501(c)(3) nonprofit. No sitting CDCR secretary was found holding shares in the organization. What exists is denser: personnel, board seats, shared lobby shops, and advocacy that loop money and access back through the same public agencies.",
    {
      x: 0.55, y: 1.55, w: 12.2, h: 0.75,
      fontFace: FB, fontSize: 14, color: C.navyMid, margin: 0,
    }
  );

  // Three concept cards
  const concepts = [
    { t: "Roles", d: "Ex-IG, ex-Secretaries, ex-legislation & reentry partnership directors leave CDCR — then reappear on the vendor side.", c: C.teal },
    { t: "Money", d: "Amity pays Mosaic; Mosaic lobbies the Legislature that funds CDCR; CDCR issues ~$305M concurrent NCB tracks to Amity.", c: C.orange },
    { t: "Access", d: "Joint STOP testimony, California Model branding, media-approval norms, LA board / GP housing seats.", c: C.green },
  ];
  concepts.forEach((k, i) => {
    const x = 0.55 + i * 4.15;
    card(s, x, 2.55, 3.95, 2.6, { accent: k.c });
    s.addText(k.t, {
      x: x + 0.3, y: 2.8, w: 3.4, h: 0.45,
      fontFace: FH, fontSize: 20, color: C.navy, bold: true, margin: 0,
    });
    s.addText(k.d, {
      x: x + 0.3, y: 3.4, w: 3.4, h: 1.5,
      fontFace: FB, fontSize: 13, color: C.slate, margin: 0,
    });
  });

  s.addText("Ground rule: we surface circular access patterns that warrant conflict, cooling-off, and sole-source scrutiny. We do not allege bribery or illegal ownership.", {
    x: 0.55, y: 5.45, w: 12.2, h: 0.5,
    fontFace: FB, fontSize: 12, color: C.slate, italic: true, margin: 0,
  });
}

// =========================================================
// 3 — Money at a glance
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "02", "WHY THE STAKES ARE HIGH");
  footer(s, 3, TOTAL);

  s.addText("The dollars that sit inside the loop", {
    x: 0.55, y: 0.95, w: 12, h: 0.45,
    fontFace: FH, fontSize: 24, color: C.navy, bold: true, margin: 0,
  });

  const metrics = [
    { v: "~$305M", l: "CDCR NCB concurrent\n(3 amendment tracks, Mar 2025)", sub: "F-002" },
    { v: "~$59M", l: "DHCS capital grants\n(Vista Ranch + Broadway)", sub: "campus build" },
    { v: "~$231M", l: "Org 990 revenue\n(FY ~2025 peak)", sub: "was ~$16M in 2016" },
    { v: "~$230k", l: "Lobby spend 2021–22\n(~$45k to Mosaic)", sub: "CalMatters" },
  ];
  metrics.forEach((m, i) => {
    const x = 0.55 + i * 3.2;
    card(s, x, 1.65, 3.05, 2.85);
    s.addText(m.v, {
      x: x + 0.2, y: 1.95, w: 2.65, h: 0.7,
      fontFace: FH, fontSize: 32, color: C.orange, bold: true, margin: 0,
    });
    s.addText(m.l, {
      x: x + 0.2, y: 2.8, w: 2.65, h: 0.95,
      fontFace: FB, fontSize: 13, color: C.navyMid, margin: 0,
    });
    s.addText(m.sub, {
      x: x + 0.2, y: 3.95, w: 2.65, h: 0.3,
      fontFace: FB, fontSize: 11, color: C.slate, italic: true, margin: 0,
    });
  });

  s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
    x: 0.55, y: 4.8, w: 12.2, h: 1.55,
    fill: { color: C.navy },
    rectRadius: 0.08,
  });
  s.addText("NCB reading note", {
    x: 0.85, y: 5.05, w: 11.5, h: 0.3,
    fontFace: FH, fontSize: 13, color: C.peach, bold: true, margin: 0,
  });
  s.addText(
    "Fourteen NCB approval rows are amendment chains — not 14 independent awards. Naive sum of amended amounts overcounts (~$832M). Concurrent reading: three tracks grown from ~$5M-scale 2019 contracts into ~$94M + $105M + $106M ≈ $305M as of the March 2025 cluster.",
    {
      x: 0.85, y: 5.4, w: 11.5, h: 0.7,
      fontFace: FB, fontSize: 13, color: C.ice, margin: 0,
    }
  );
}

// =========================================================
// 4 — Full circular map
// =========================================================
{
  const s = pres.addSlide();
  bg(s, true);
  eyebrow(s, "03", "THE CIRCLE", true);
  footer(s, 4, TOTAL, true);

  s.addText("How influence and money recirculate", {
    x: 0.55, y: 0.9, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.white, bold: true, margin: 0,
  });

// Node boxes in a cycle: Legislature top, Mosaic right, Vendors bottom, CDCR left
  const nodes = [
    { x: 4.4, y: 1.45, w: 4.5, h: 0.95, t: "CA Legislature / Budget", d: "Senate Budget Sub 5 — Corrections", fill: C.navyCard, edge: C.gold },
    { x: 8.7, y: 2.85, w: 4.0, h: 1.15, t: "Mosaic Solutions", d: "Cate · D. Kernan · K. Prizmich Kernan\nLobby / procurement / reentry", fill: C.navyCard, edge: C.orange },
    { x: 4.15, y: 4.55, w: 5.0, h: 1.15, t: "Amity · HealthRight · WestCare", d: "STOP primes  ·  Amity ~$305M NCB tracks", fill: C.navyCard, edge: C.teal },
    { x: 0.55, y: 2.85, w: 4.0, h: 1.15, t: "CDCR", d: "DRP / STOP / NCB awards\nBond on “California Model” page", fill: C.navyCard, edge: C.peach },
  ];

  nodes.forEach((n) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x: n.x, y: n.y, w: n.w, h: n.h,
      fill: { color: n.fill },
      line: { color: n.edge, width: 1.5 },
      rectRadius: 0.08,
    });
    s.addText(n.t, {
      x: n.x + 0.2, y: n.y + 0.15, w: n.w - 0.4, h: 0.35,
      fontFace: FH, fontSize: 14, color: C.white, bold: true, margin: 0,
    });
    s.addText(n.d, {
      x: n.x + 0.2, y: n.y + 0.5, w: n.w - 0.4, h: 0.55,
      fontFace: FB, fontSize: 11, color: C.ice2, margin: 0,
    });
  });

  // Edge labels as pill badges (positioned in the gaps between nodes)
  const arrows = [
    { x: 9.05, y: 2.4, w: 2.0, t: "lobby / testify ↑" },
    { x: 9.05, y: 4.2, w: 2.2, t: "paid by vendors ↓" },
    { x: 2.0, y: 4.2, w: 2.2, t: "← STOP contracts" },
    { x: 1.8, y: 2.4, w: 2.5, t: "ex-CDCR → Mosaic" },
  ];
  arrows.forEach((a) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x: a.x, y: a.y, w: a.w, h: 0.32,
      fill: { color: "1A2A3C" },
      rectRadius: 0.06,
      line: { color: C.orange, width: 0.75 },
    });
    s.addText(a.t, {
      x: a.x, y: a.y, w: a.w, h: 0.32,
      fontFace: FB, fontSize: 10, color: C.peach, align: "center", valign: "middle", margin: 0,
    });
  });

  s.addText(
    "Read clockwise: people who set or oversaw CDCR reentry later get paid (via Mosaic) to influence the budget apparatus that funds Amity’s contracts.",
    {
      x: 0.55, y: 6.05, w: 12.2, h: 0.4,
      fontFace: FB, fontSize: 13, color: C.ice2, margin: 0,
    }
  );
}

// =========================================================
// 5 — Loop 1: Mosaic partners
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "04", "LOOP 1 — MOSAIC SOLUTIONS");
  footer(s, 5, TOTAL);

  s.addText("The strongest CDCR personnel overlap", {
    x: 0.55, y: 0.9, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  const people = [
    {
      name: "Matthew Cate",
      role: "Mosaic partner",
      past: "CA Inspector General → CDCR Secretary (Schwarzenegger & Brown) → CSAC ED",
      link: "Amity is a paying client while holding large CDCR NCBs",
    },
    {
      name: "Darby Kernan",
      role: "Mosaic partner",
      past: "CDCR Asst. Secretary (Legislation) → Senate Pro Tem consultant → CSAC justice lobby",
      link: "Testifies in Senate Budget Sub 5 for Amity + HealthRight + WestCare",
    },
    {
      name: "Kathy Prizmich Kernan",
      role: "Mosaic partner",
      past: "CDCR Deputy Dir., Community Partnerships → DGS → GEO Care VP (reentry BD)",
      link: "Ran CDCR reentry partnerships → sold reentry for GEO → lobbies for Amity",
    },
    {
      name: "Scott Kernan",
      role: "Spouse (not Mosaic)",
      past: "Career CDCR → CDCR Secretary 2016–Aug 2018",
      link: "GEO Group board director since Sep 2018 (SEC) — household in STOP market",
    },
  ];

  people.forEach((p, i) => {
    const col = i % 2;
    const row = Math.floor(i / 2);
    const x = 0.55 + col * 6.4;
    const y = 1.45 + row * 2.45;
    card(s, x, y, 6.15, 2.25, { accent: i === 3 ? C.gold : C.orange });
    s.addText(p.name, {
      x: x + 0.25, y: y + 0.2, w: 4.2, h: 0.35,
      fontFace: FH, fontSize: 16, color: C.navy, bold: true, margin: 0,
    });
    s.addText(p.role, {
      x: x + 4.2, y: y + 0.22, w: 1.7, h: 0.3,
      fontFace: FB, fontSize: 11, color: C.orange, align: "right", bold: true, margin: 0,
    });
    s.addText("PUBLIC PATH", {
      x: x + 0.25, y: y + 0.65, w: 5.6, h: 0.22,
      fontFace: FH, fontSize: 9, color: C.slate, bold: true, charSpacing: 1, margin: 0,
    });
    s.addText(p.past, {
      x: x + 0.25, y: y + 0.88, w: 5.6, h: 0.5,
      fontFace: FB, fontSize: 12, color: C.navyMid, margin: 0,
    });
    s.addText("CIRCULAR LINK", {
      x: x + 0.25, y: y + 1.4, w: 5.6, h: 0.22,
      fontFace: FH, fontSize: 9, color: C.orange, bold: true, charSpacing: 1, margin: 0,
    });
    s.addText(p.link, {
      x: x + 0.25, y: y + 1.62, w: 5.6, h: 0.45,
      fontFace: FB, fontSize: 12, color: C.navyMid, margin: 0,
    });
  });
}

// =========================================================
// 6 — Kernan household triangle
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "05", "FOCUS — THE KERNAN HOUSEHOLD");
  footer(s, 6, TOTAL);

  s.addText("One household bridges CDCR, GEO, and Amity’s lobby shop", {
    x: 0.55, y: 0.9, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  // Three large nodes
  const tri = [
    { x: 0.7, y: 1.7, t: "Scott Kernan", d: "CDCR Secretary\n2016 – Aug 2018\n\nThen: GEO Group\nboard director (SEC)", accent: C.navy },
    { x: 4.85, y: 1.7, t: "Kathy Prizmich Kernan", d: "CDCR Deputy Dir.\nCommunity Partnerships\n\nThen: GEO Care VP\n→ Mosaic partner", accent: C.orange },
    { x: 9.0, y: 1.7, t: "Amity / STOP peers", d: "Mosaic client\n\nShares market with\nGEO Reentry under\nSTOP program", accent: C.teal },
  ];
  tri.forEach((n) => {
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x: n.x, y: n.y, w: 3.6, h: 3.2,
      fill: { color: C.white },
      rectRadius: 0.1,
      shadow: { type: "outer", color: "000000", blur: 12, offset: 3, angle: 135, opacity: 0.1 },
    });
    s.addShape(pres.shapes.RECTANGLE, {
      x: n.x, y: n.y, w: 3.6, h: 0.12, fill: { color: n.accent },
    });
    s.addText(n.t, {
      x: n.x + 0.25, y: n.y + 0.4, w: 3.1, h: 0.55,
      fontFace: FH, fontSize: 16, color: C.navy, bold: true, margin: 0,
    });
    s.addText(n.d, {
      x: n.x + 0.25, y: n.y + 1.15, w: 3.1, h: 1.7,
      fontFace: FB, fontSize: 14, color: C.navyMid, margin: 0,
    });
  });

  // Link labels between cards
  s.addText("⟷  spouse  ·  GEO related-party disclosures", {
    x: 0.7, y: 5.05, w: 7.75, h: 0.28,
    fontFace: FB, fontSize: 12, color: C.orange, margin: 0, align: "center",
  });
  s.addText("⟷  same STOP competitive set", {
    x: 4.85, y: 5.05, w: 7.75, h: 0.28,
    fontFace: FB, fontSize: 12, color: C.orange, margin: 0, align: "center",
  });

  s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
    x: 0.55, y: 5.55, w: 12.2, h: 1.15,
    fill: { color: C.creamDark },
    rectRadius: 0.06,
  });
  s.addText(
    "Why it matters: competitor/co-contractor networks (Amity vs GEO) share household and lobby-shop proximity. That is structural conflict optics — not proof that any contract was steered illegally.",
    {
      x: 0.8, y: 5.8, w: 11.7, h: 0.7,
      fontFace: FB, fontSize: 13, color: C.navyMid, margin: 0,
    }
  );
}

// =========================================================
// 7 — STOP multi-prime
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "06", "LOOP 2 — STOP MULTI-PRIME + SHARED LOBBY");
  footer(s, 7, TOTAL);

  s.addText("Competitors share one Sacramento shop", {
    x: 0.55, y: 0.9, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  // Table header
  const headers = ["Entity", "Role in STOP / reentry", "Overlap"];
  const rows = [
    ["Amity (Epidaurus)", "Prime; CDCR NCBs ~$305M concurrent", "Mosaic client"],
    ["HealthRight 360", "STOP peer", "Mosaic client (same hearings)"],
    ["WestCare California", "STOP peer", "Mosaic client"],
    ["GEO Reentry", "STOP peer; co-defendant w/ Amity*", "Scott Kernan on GEO board;\nKathy was GEO Care BD lead"],
  ];

  // Header bar
  s.addShape(pres.shapes.RECTANGLE, {
    x: 0.55, y: 1.5, w: 12.2, h: 0.5,
    fill: { color: C.navy },
  });
  const cols = [0.7, 3.6, 8.3];
  const colW = [2.8, 4.5, 4.2];
  headers.forEach((h, i) => {
    s.addText(h, {
      x: cols[i], y: 1.58, w: colW[i], h: 0.35,
      fontFace: FH, fontSize: 12, color: C.white, bold: true, margin: 0,
    });
  });

  rows.forEach((r, ri) => {
    const y = 2.05 + ri * 0.85;
    s.addShape(pres.shapes.RECTANGLE, {
      x: 0.55, y, w: 12.2, h: 0.85,
      fill: { color: ri % 2 === 0 ? C.white : C.creamDark },
    });
    r.forEach((cell, ci) => {
      s.addText(cell, {
        x: cols[ci], y: y + 0.15, w: colW[ci], h: 0.6,
        fontFace: FB, fontSize: 13,
        color: ci === 0 ? C.navy : C.navyMid,
        bold: ci === 0, margin: 0, valign: "middle",
      });
    });
  });

  s.addText("* Clear & Convincing / Roach litigation; Roach later federally convicted — not Amity.", {
    x: 0.55, y: 5.55, w: 12.2, h: 0.3,
    fontFace: FB, fontSize: 11, color: C.slate, italic: true, margin: 0,
  });
  s.addText(
    "CalMatters (2023): STOP is run by four private contractors, some with ties to former California prison leaders — this map is the concrete instance of that sentence.",
    {
      x: 0.55, y: 5.95, w: 12.2, h: 0.55,
      fontFace: FB, fontSize: 13, color: C.navyMid, margin: 0,
    }
  );
}

// =========================================================
// 8 — Soft capture + LA loop
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "07", "LOOPS 3 & 4 — SOFT CAPTURE + LA NETWORK");
  footer(s, 8, TOTAL);

  s.addText("Reputational access and city-side board overlap", {
    x: 0.55, y: 0.9, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  // Left column — soft
  card(s, 0.55, 1.5, 6.0, 5.0, { accent: C.teal });
  s.addText("Loop 3  ·  Soft institutional capture", {
    x: 0.85, y: 1.75, w: 5.4, h: 0.4,
    fontFace: FH, fontSize: 15, color: C.navy, bold: true, margin: 0,
  });
  const soft = [
    { h: "California Model page", b: "CDCR publicly platforms Doug Bond (Amity CEO) as partner visionary while Amity is a large paid vendor." },
    { h: "Media approval clause", b: "Amity told CBS it needs CDCR approval before speaking to media — messaging coordination payor ↔ payee." },
    { h: "NCB path", b: "Same department that once employed Mosaic partners issues non-competitive multi-year authorizations to Mosaic’s client." },
    { h: "Joint ceremonies", b: "DRP graduations and partnership events reinforce shared branding." },
  ];
  soft.forEach((item, i) => {
    const y = 2.3 + i * 0.95;
    s.addText(item.h, {
      x: 0.85, y, w: 5.4, h: 0.28,
      fontFace: FH, fontSize: 13, color: C.orange, bold: true, margin: 0,
    });
    s.addText(item.b, {
      x: 0.85, y: y + 0.28, w: 5.4, h: 0.55,
      fontFace: FB, fontSize: 12, color: C.navyMid, margin: 0,
    });
  });

  // Right column — LA
  card(s, 6.8, 1.5, 6.0, 5.0, { accent: C.gold });
  s.addText("Loop 4  ·  LA public-grant / housing", {
    x: 7.1, y: 1.75, w: 5.4, h: 0.4,
    fontFace: FH, fontSize: 15, color: C.navy, bold: true, margin: 0,
  });
  const la = [
    { h: "Robert Sainz — Amity board", b: "~30 years City of LA (Asst. GM Economic Development; large public grant portfolios). Career awarding public funds → board of major publicly funded reentry vendor." },
    { h: "Antonio Manning — Amity board", b: "CRCD board president; LAHSA / HOPE LA / housing finance. City housing docs reference Amity Project 68th Street LLC in CRCD-related structures." },
    { h: "GP-seat circularity", b: "Developer/GP role in publicly subsidized deals + board overlap — not CDCR equity ownership." },
  ];
  la.forEach((item, i) => {
    const y = 2.35 + i * 1.25;
    s.addText(item.h, {
      x: 7.1, y, w: 5.4, h: 0.28,
      fontFace: FH, fontSize: 13, color: C.orange, bold: true, margin: 0,
    });
    s.addText(item.b, {
      x: 7.1, y: y + 0.3, w: 5.4, h: 0.85,
      fontFace: FB, fontSize: 12, color: C.navyMid, margin: 0,
    });
  });
}

// =========================================================
// 9 — Timeline
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "08", "TIMELINE");
  footer(s, 9, TOTAL);

  s.addText("From overseeing the system to advocating for vendors", {
    x: 0.55, y: 0.9, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  // Horizontal timeline line
  s.addShape(pres.shapes.LINE, {
    x: 0.8, y: 3.5, w: 11.7, h: 0,
    line: { color: C.sand, width: 3 },
  });

  const events = [
    { y: 1.5, x: 0.55, yr: "Pre-2011", t: "Cate = Inspector General overseeing CDCR" },
    { y: 4.0, x: 2.2, yr: "2011–12", t: "Cate = CDCR Secretary; realignment era" },
    { y: 1.5, x: 3.9, yr: "2014–18", t: "Darby: Senate Pro Tem / CSAC; Kathy: CDCR partnerships → GEO" },
    { y: 4.0, x: 5.6, yr: "2016–18", t: "Scott Kernan = CDCR Secretary" },
    { y: 1.5, x: 7.3, yr: "2018", t: "Kernan → GEO board; Bond becomes Amity CEO" },
    { y: 4.0, x: 9.0, yr: "2021–22", t: "Mosaic lobbies Amity bloc (~$230k / ~$45k Mosaic)" },
    { y: 1.5, x: 10.7, yr: "2023–25", t: "NCB ~$100M tracks; Darby testifies Sub 5 for Amity bloc" },
  ];

  events.forEach((e, i) => {
    const cx = e.x + 0.85;
    // Dot on line
    s.addShape(pres.shapes.OVAL, {
      x: cx - 0.1, y: 3.4, w: 0.22, h: 0.22,
      fill: { color: C.orange },
    });
    // Vertical stub
    const stubUp = e.y < 3.5;
    s.addShape(pres.shapes.LINE, {
      x: cx, y: stubUp ? 2.85 : 3.55, w: 0, h: stubUp ? 0.55 : 0.4,
      line: { color: C.sand, width: 1.25 },
    });
    s.addText(e.yr, {
      x: e.x, y: e.y, w: 1.9, h: 0.3,
      fontFace: FH, fontSize: 12, color: C.orange, bold: true, margin: 0, align: "center",
    });
    s.addText(e.t, {
      x: e.x, y: e.y + 0.35, w: 1.95, h: 1.0,
      fontFace: FB, fontSize: 11, color: C.navyMid, margin: 0, align: "center",
    });
  });

  s.addText("Ongoing: Bond featured on CDCR “California Model” site while Amity remains a large paid STOP / reentry vendor.", {
    x: 0.55, y: 6.15, w: 12.2, h: 0.4,
    fontFace: FB, fontSize: 13, color: C.slate, italic: true, margin: 0,
  });
}

// =========================================================
// 10 — What is NOT established
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "09", "INTELLECTUAL HONESTY");
  footer(s, 10, TOTAL);

  s.addText("What is not established", {
    x: 0.55, y: 0.9, w: 12, h: 0.4,
    fontFace: FH, fontSize: 22, color: C.navy, bold: true, margin: 0,
  });

  const nots = [
    { claim: "Sitting CDCR secretary owns shares of Amity", status: "Not found (nonprofit)" },
    { claim: "Cate / Kernan personally own Epidaurus real estate", status: "Not found this pass" },
    { claim: "Lobbying caused specific NCB awards", status: "Not proven — sequence & access only" },
    { claim: "Sainz steered a City contract to Amity while at City", status: "Not proven — career adjacency only" },
    { claim: "Illegal revolving-door statute violation", status: "Not alleged — cooling-off not audited yet" },
    { claim: "Criminal indictment of Bond / org", status: "Null in open-web search (F-010)" },
  ];

  nots.forEach((n, i) => {
    const y = 1.5 + i * 0.75;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x: 0.55, y, w: 12.2, h: 0.65,
      fill: { color: i % 2 === 0 ? C.white : C.creamDark },
      rectRadius: 0.05,
    });
    s.addShape(pres.shapes.OVAL, {
      x: 0.8, y: y + 0.18, w: 0.3, h: 0.3,
      fill: { color: C.slate },
    });
    s.addText("✕", {
      x: 0.8, y: y + 0.18, w: 0.3, h: 0.3,
      fontFace: FH, fontSize: 12, color: C.white, align: "center", valign: "middle", margin: 0,
    });
    s.addText(n.claim, {
      x: 1.3, y: y + 0.15, w: 7.0, h: 0.35,
      fontFace: FB, fontSize: 14, color: C.navy, margin: 0,
    });
    s.addText(n.status, {
      x: 8.4, y: y + 0.15, w: 4.1, h: 0.35,
      fontFace: FB, fontSize: 13, color: C.slate, italic: true, align: "right", margin: 0,
    });
  });
}

// =========================================================
// 11 — Why it matters / scrutiny
// =========================================================
{
  const s = pres.addSlide();
  bg(s, false);
  eyebrow(s, "10", "WHY THIS WARRANTS REVIEW");
  footer(s, 11, TOTAL);

  s.addText("Circular access justifies heightened scrutiny — not a conviction", {
    x: 0.55, y: 0.9, w: 12, h: 0.4,
    fontFace: FH, fontSize: 20, color: C.navy, bold: true, margin: 0,
  });

  const checks = [
    { n: "01", t: "Sole-source / NCB justifications", d: "Written while ex-officials sell access (F-002). Review unit rates and amendment growth vs peers." },
    { n: "02", t: "Unit rates vs shared lobby peers", d: "Amity, HealthRight, WestCare share Mosaic — compare pricing and outcomes across STOP primes." },
    { n: "03", t: "Cooling-off / conflict rules", d: "Map Cate, Darby Kernan, Kathy Prizmich Kernan exit dates vs first paid advocacy for Amity." },
    { n: "04", t: "LA housing GP LLCs", d: "Amity Project * Street entities — SOS bizfile + LAHD packages; board members’ other orgs." },
    { n: "05", t: "Budget ask transparency", d: "Full Form 625 issue codes: which bills / budget items Mosaic filed for Amity (2021–2026)." },
    { n: "06", t: "Oversight alumni as vendor advocates", d: "Appearance that people who supervised spend streams later advocate for the same streams." },
  ];

  checks.forEach((c, i) => {
    const col = i % 2;
    const row = Math.floor(i / 2);
    const x = 0.55 + col * 6.4;
    const y = 1.5 + row * 1.65;
    card(s, x, y, 6.15, 1.5, { accent: C.orange });
    s.addText(c.n, {
      x: x + 0.25, y: y + 0.25, w: 0.7, h: 0.35,
      fontFace: FH, fontSize: 18, color: C.orange, bold: true, margin: 0,
    });
    s.addText(c.t, {
      x: x + 1.0, y: y + 0.28, w: 4.8, h: 0.35,
      fontFace: FH, fontSize: 14, color: C.navy, bold: true, margin: 0,
    });
    s.addText(c.d, {
      x: x + 0.25, y: y + 0.75, w: 5.65, h: 0.55,
      fontFace: FB, fontSize: 12, color: C.slate, margin: 0,
    });
  });
}

// =========================================================
// 12 — Close / sources
// =========================================================
{
  const s = pres.addSlide();
  bg(s, true);

  s.addShape(pres.shapes.RECTANGLE, {
    x: 0, y: 0, w: 0.14, h: 7.5, fill: { color: C.orange },
  });

  s.addText("SOURCES & NEXT STEPS", {
    x: 0.7, y: 0.6, w: 11, h: 0.35,
    fontFace: FH, fontSize: 12, color: C.peach, bold: true, charSpacing: 3, margin: 0,
  });

  s.addText("Keep the circle honest.", {
    x: 0.7, y: 1.1, w: 11, h: 0.55,
    fontFace: FH, fontSize: 28, color: C.white, bold: true, margin: 0,
  });

  s.addText(
    "Primary narrative: docs/RESEARCH_epidaurus_amity_foundation.md §6c\nFindings: F-002 (money), F-009 (lobby), F-011 (circular map)\nAlso: mosaicsol.com bios · CalMatters STOP series · Digital Democracy hearings · GEO SEC/proxy",
    {
      x: 0.7, y: 1.85, w: 11.5, h: 1.3,
      fontFace: FB, fontSize: 14, color: C.ice2, margin: 0,
    }
  );

  // Open work chips
  const opens = [
    "Multi-year Form 625 (2021–26)",
    "Cooling-off timeline audit",
    "Amity Project * LLC SOS map",
    "FI$Cal / eProcure NCB PRAs",
    "Budget item ask codes",
  ];
  opens.forEach((o, i) => {
    const x = 0.7 + (i % 3) * 4.0;
    const y = 3.5 + Math.floor(i / 3) * 0.7;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
      x, y, w: 3.8, h: 0.55,
      fill: { color: C.navyCard },
      rectRadius: 0.06,
      line: { color: "2A3548", width: 1 },
    });
    s.addText(o, {
      x: x + 0.15, y: y + 0.12, w: 3.5, h: 0.35,
      fontFace: FB, fontSize: 12, color: C.ice, margin: 0, align: "center",
    });
  });

  s.addText("Vibes Against Fraud  ·  July 2026  ·  We surface anomalies. We don’t accuse.", {
    x: 0.7, y: 6.5, w: 11.5, h: 0.35,
    fontFace: FB, fontSize: 13, color: C.slateLite, margin: 0,
  });
}

pres.writeFile({
  fileName: "C:/Collabs/vibes-against-fraud/docs/presentations/Amity_Circular_Relationships.pptx",
}).then(() => console.log("Wrote Amity_Circular_Relationships.pptx"));
