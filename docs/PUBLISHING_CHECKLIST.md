# Publishing Checklist (before pushing this repo public)

Privacy scrub completed 2026-07-18 by Claude. Repo state at scrub time: no
credentials, no personal identifiers of the maintainer, no absolute machine
paths in shippable files, no git history yet. Redo the quick checks below if
substantial new content lands before you publish.

## One-time setup (do these in order)

- [ ] **Git identity — IMPORTANT.** Your *global* git config uses your personal
  email, which would be embedded in every commit. Before the first commit, set
  a repo-local identity using GitHub's noreply address:
  ```
  git init
  git config user.name "<your GitHub username>"
  git config user.email "<your-github-username>@users.noreply.github.com"
  ```
  (Also enable "Block command line pushes that expose my email" in GitHub
  Settings → Emails.)
- [ ] The existing `.git/` folder is an empty leftover — delete it before
  `git init` if git complains.
- [ ] **Verify the ignore boundary:** after `git init`, run `git status` and
  confirm `data/`, `db/`, `node_modules/`, `.venv/`, `.agents/`, `.codex-tmp/`
  are NOT listed. `data/entity_match_review.csv` (42k person-name pairs from
  public datasets) must never be committed.
- [x] **License:** DONE — MIT, copyright "The Vibes Against Fraud Project"
  (deliberately anonymous so the LICENSE file doesn't undo the privacy scrub).
  CONTRIBUTING.md sets the governance: anyone can fork/use freely; changes to
  this repo merge only with maintainer approval.
- [ ] **GitHub-side settings that enforce "only I approve":** you alone have
  write access by default — don't add collaborators. Optionally: Settings →
  Branches → add a branch protection rule on `main` requiring pull-request
  review, so even your own account can't push unreviewed by accident.
- [ ] **Human read-through** of `docs/FINDINGS.md` and every `docs/RESEARCH_*.md`
  before pushing. These name real people and organizations from public records
  with warrants-review framing. The disclaimers cover the framing, but you are
  the publisher — read what you're publishing and remove anything you're not
  comfortable defending.

## What the scrub checked (2026-07-18)

| Check | Result |
|---|---|
| Maintainer name/email/username in repo files | none found |
| Credentials, API keys, tokens | none found ("Secretary" false-positives only) |
| Absolute machine paths in .py/.sql/.md/.html | none found |
| Git commit history | none exists yet |
| Person-level data files | present under `data/` → now fully gitignored |
| Named private individuals in docs | present, from public records, disclaimer added to README — maintainer review required |

## Ongoing hygiene

- New data files go under `data/` (gitignored) — never elsewhere.
- Findings naming individuals must keep the "warrants review, not accusation"
  framing and cite the public record they come from.
- If a named party disputes something, correct or annotate promptly and note
  the correction in the finding (goodwill matters legally and ethically).
