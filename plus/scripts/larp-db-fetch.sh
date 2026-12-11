#!/bin/bash
# Fills db/ (plain-text JSON Lines, one record per line; open in any text editor, grep or jq) with:
#   prs.jsonl           every larpcity/larp pull request (open, merged, closed)
#   forks.jsonl         the 10 most-starred forks + the 5 newest
#   fork_commits.jsonl  each of those forks' commits that upstream main does not have
#   forgejo_prs.jsonl   PRs on git.larpcity.xyz (Forgejo, the primary repo since 2026-12; GitHub is its read-only
#                       mirror). Numbers above ~#5300 differ between the two sites: same number, different PR.
# Unauthenticated GitHub API: 60 requests an hour; one run uses about 40.
set -e
P="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"; D="$P/db"; R=larpcity/larp; A=https://api.github.com
mkdir -p "$D"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
get() { curl -sf -H 'Accept: application/vnd.github+json' "$A/$1"; }

# PRs: 100 a page until a page comes back short
p=1; : > $T/prs
while :; do get "repos/$R/pulls?state=all&per_page=100&page=$p" > $T/page; n=$(jq length $T/page)
  jq -c '.[]|{number,title,state,merged:(.merged_at!=null),merged_at,created_at,updated_at,
    author:.user.login,branch:.head.label,draft,labels:[.labels[].name],url:.html_url,body}' $T/page >> $T/prs
  [ "$n" -lt 100 ] && break; p=$((p+1)); done
sort -u $T/prs | jq -sc 'sort_by(-.number)|.[]' > "$D/prs.jsonl"

# Forks: top 10 by stars + 5 newest, without duplicates
{ get "repos/$R/forks?sort=stargazers&per_page=10" | jq -c '.[]|. + {picked:"top-stars"}'
  get "repos/$R/forks?sort=newest&per_page=5"      | jq -c '.[]|. + {picked:"newest"}'; } |
  jq -sc 'unique_by(.full_name)|sort_by(-.stargazers_count)|.[]|{full_name,picked,stars:.stargazers_count,
    created_at,pushed_at,default_branch,description,url:.html_url}' > "$D/forks.jsonl"

# Each fork's commits that are not on upstream main (compare returns up to 250)
: > "$D/fork_commits.jsonl"
jq -r '"\(.full_name) \(.default_branch)"' "$D/forks.jsonl" | while read f b; do
  o=${f%%/*}; get "repos/$R/compare/main...$o:$b" > $T/cmp || { echo "compare failed: $f" >&2; continue; }
  jq -c --arg f "$f" '.ahead_by as $a|.behind_by as $bh|.commits[]|{fork:$f,ahead_by:$a,behind_by:$bh,
    sha:.sha[:12],date:.commit.author.date,author:.commit.author.name,message:.commit.message,
    url:.html_url}' $T/cmp >> "$D/fork_commits.jsonl"; done

# Forgejo PRs (no rate limit seen; 50 a page)
F=https://git.larpcity.xyz/api/v1/repos/larpcity/larp; p=1; : > $T/fprs
while :; do curl -sf "$F/pulls?state=all&limit=50&page=$p" > $T/page || break; n=$(jq length $T/page)
  jq -c '.[]|{number,title,state,merged,merged_at,created_at,updated_at,author:.user.login,branch:.head.label,
    draft,labels:[.labels[].name],url:.html_url,body,site:"forgejo"}' $T/page >> $T/fprs
  [ "$n" -lt 50 ] && break; p=$((p+1)); done
[ -s $T/fprs ] && sort -u $T/fprs | jq -sc 'unique_by(.number)|sort_by(-.number)|.[]' > "$D/forgejo_prs.jsonl"

date -Iseconds > "$D/fetched-at.txt"
wc -l "$D"/*.jsonl; curl -s $A/rate_limit | jq -r '"API requests left this hour: \(.rate.remaining)"'
