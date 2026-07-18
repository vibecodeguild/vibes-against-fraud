"""Pull CourtListener hits + write DHCS license snapshot for Amity research."""
from __future__ import annotations

import csv
import json
import sys
import urllib.parse
import urllib.request
from pathlib import Path

sys.stdout.reconfigure(encoding="utf-8", errors="replace")
OUT = Path("data/raw/research_amity")
OUT.mkdir(parents=True, exist_ok=True)

UA = {"User-Agent": "vibes-against-fraud research (open data)"}


def get_json(url: str):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=90) as r:
        return json.load(r)


def courtlistener(q: str, typ: str = "r", pages: int = 2):
    hits = []
    for page in range(1, pages + 1):
        params = urllib.parse.urlencode({"type": typ, "q": q, "page": page})
        url = f"https://www.courtlistener.com/api/rest/v4/search/?{params}"
        try:
            data = get_json(url)
        except Exception as e:
            print("CL fail", q, typ, e)
            return hits
        for hit in data.get("results") or []:
            hits.append(hit)
        if not data.get("next"):
            break
    return hits


def main():
    all_hits = []
    for q in [
        "Epidaurus",
        '"Amity Foundation"',
        "Amity Foundation wage",
        "23STCV15168",
    ]:
        for typ in ("r", "o", "d"):  # RECAP, opinions, dockets
            hits = courtlistener(q, typ, pages=1)
            print(f"q={q!r} type={typ} n={len(hits)}")
            for h in hits[:8]:
                print(
                    " ",
                    h.get("caseName") or h.get("caseNameFull") or h.get("docketNumber"),
                    "|",
                    h.get("docketNumber"),
                    "|",
                    h.get("court"),
                    "|",
                    h.get("dateFiled") or h.get("dateArgued"),
                )
            all_hits.extend(hits)

    (OUT / "courtlistener_hits.json").write_text(
        json.dumps(all_hits, indent=2)[:500000], encoding="utf-8"
    )
    print("wrote courtlistener_hits.json", len(all_hits))

    # DHCS license snapshot already downloaded
    p = OUT / "dhcs_sud_facilities.csv"
    if p.exists():
        with p.open(encoding="utf-8-sig", newline="") as f:
            rows = [
                row
                for row in csv.DictReader(f)
                if "amity" in " ".join(row.values()).lower()
                or "epidaurus" in " ".join(row.values()).lower()
            ]
        out_csv = OUT / "dhcs_amity_licenses_snapshot.csv"
        if rows:
            with out_csv.open("w", encoding="utf-8", newline="") as f:
                w = csv.DictWriter(f, fieldnames=rows[0].keys())
                w.writeheader()
                w.writerows(rows)
            print("wrote", out_csv, len(rows), "rows")


if __name__ == "__main__":
    main()
