# db: larp PRs and forks

Plain text, no program needed: JSON Lines, one record per line. Open in any text editor; search with `grep`,
query with `jq` (e.g. `jq -r 'select(.state=="open")|"\(.number) \(.title)"' db/prs.jsonl`).

| File | One line per |
|---|---|
| `prs.jsonl` | larpcity/larp pull request, every state: number, title, state, merged, dates, author, branch, labels, url, body |
| `forks.jsonl` | fork: the 10 most-starred + the 5 newest (`picked`), stars, dates, default branch |
| `fork_commits.jsonl` | commit a fork has that upstream `main` does not (`ahead_by`/`behind_by` per fork; GitHub returns at most 250 per fork) |
| `forgejo_prs.jsonl` | PR on git.larpcity.xyz (Forgejo, larpcity's primary repo since 2026-12; GitHub is its mirror). Above ~#5300 numbers differ between the sites. Field `site: forgejo`. Forgejo-only ones get verdicts of kind `fpr` |
| `fetched-at.txt` | when the data was fetched |

Refresh: `scripts/larp-db-fetch.sh` (about 40 of the 60 unauthenticated GitHub API requests an hour).
