# Contributing

Thanks for your interest. Ground rules are short:

## How it works

- **Everything is MIT-licensed** — you can fork and do whatever you want with
  your copy, no permission needed.
- **Changes to THIS repository require maintainer approval.** Open a pull
  request; nothing merges without the maintainer's review. Direct pushes are
  limited to the maintainer.

## What's most welcome

1. **Corrections** — especially anything involving a named person or
   organization. If a finding is wrong or missing context, say so with a
   source; these get priority handling.
2. **Reproduction reports** — run an `analysis/` query against the public
   sources in `docs/DATASETS.md` and tell us if you get different numbers.
3. **New analyses** — follow the conventions in [AGENTS.md](AGENTS.md): one
   question per file in `analysis/`, findings phrased as "warrants review"
   (never accusations), innocent explanations considered in writing.
4. **New public data sources** — add candidates to `docs/PRIORITY_DATASETS.md`
   with URLs; don't commit data files (all of `data/` and `db/` are gitignored).

## Hard rules for content

- No accusations. Findings describe anomalies in public data and always
  consider innocent explanations. See the README disclaimer — it applies to
  every contribution.
- Public records only. No doxxing, no private information about anyone, no
  data obtained from non-public sources.
- Every number must be reproducible from a committed query + a documented
  public source.
