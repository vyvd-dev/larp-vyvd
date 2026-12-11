#!/usr/bin/env python3
"""Sort every PR and fork commit in db/ into want / maybe / skip with OpenJev (a Jev-style decision model).

Needs llama-server running OpenJev on LLAMA (default http://127.0.0.1:8192): see scripts/larp-db-filter.sh.
Writes db/verdicts.jsonl, one line per item: kind, id, title, verdict, confidence, p (probability per option),
want_words / avoid_words (which listed words matched). Items already in verdicts.jsonl are skipped, so a run
can be stopped and started again. FORCE=1 redoes everything. LIMIT=n stops after n new items (for tests).
BODY=chars of text per item (1500), JOBS=requests at once (6).
"""
import json, os, re, sys, time, urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

DB = Path(__file__).resolve().parent.parent / "db"
LLAMA = os.environ.get("LLAMA", "http://127.0.0.1:8192")
BODY = int(os.environ.get("BODY", 1500))  # characters of PR text / commit message sent
JOBS = int(os.environ.get("JOBS", 6))  # requests at once; llama-server needs as many slots (-np)
WORDS = json.loads((DB / "words.json").read_text())

QUESTION = """Should this change go into our private build of larp? Our setup: Linux, Proton/Wine (vkd3d, Vulkan), AMD RX 9070 XT (RDNA4, RADV).
We want: performance and frame pacing, AMD/Radeon fixes, Linux/Proton fixes, shader translation and pipeline fixes,
graphical glitch fixes, memory/VRAM and crash fixes, frame generation, FSR and in-game settings.
We do not want changes that only help NVIDIA, Intel or Windows, or only touch docs, tests, CI or translations.
A change naming NVIDIA, Intel or Windows still counts as wanted when it changes shared code (shader translator,
GPU core, loader, memory, audio, input) or helps every vendor or platform."""
OPTIONS = [("A", "want", "wanted: it helps our Linux + AMD setup"),
           ("B", "maybe", "maybe: could help us, unclear or mixed"),
           ("C", "skip", "skip: does not help our setup")]


def words_in(text, words):
    t = text.lower()
    return [w for w in words if re.search(r"(?<![a-z0-9])" + re.escape(w.lower()) + r"(?![a-z0-9])", t)]


def ask(state):
    q = QUESTION
    opts = "\n".join(f"[{l}] {d}" for l, _, d in OPTIONS)
    msg = f"State:\n{state}\n\nQuestion: {q}\nOptions:\n{opts}\n\nAnswer with the letter of the best option only."
    body = {"messages": [{"role": "user", "content": msg}], "max_tokens": 1, "temperature": 0,
            "logprobs": True, "top_logprobs": 20, "chat_template_kwargs": {"enable_thinking": False}}
    req = urllib.request.Request(LLAMA + "/v1/chat/completions", json.dumps(body).encode(),
                                 {"Content-Type": "application/json"})
    r = json.load(urllib.request.urlopen(req, timeout=300))
    top = r["choices"][0]["logprobs"]["content"][0]["top_logprobs"]
    raw = {}
    for t in top:
        k = t["token"].strip().strip("[]")
        if k in ("A", "B", "C") and k not in raw:
            raw[k] = 2.718281828 ** t["logprob"]
    s = sum(raw.values()) or 1
    p = {name: round(raw.get(l, 0) / s, 3) for l, name, _ in OPTIONS}
    best = max(p, key=p.get)
    return best, p[best], p


def items():
    for line in open(DB / "prs.jsonl"):
        r = json.loads(line)
        body = (r.get("body") or "")[:BODY]
        st = (f"Pull request #{r['number']} ({r['state']}{', merged' if r['merged'] else ''}) by {r['author']}\n"
              f"Title: {r['title']}\nLabels: {', '.join(r['labels']) or 'none'}\n\n{body}")
        yield "pr", str(r["number"]), r["title"], st
    # Forgejo (git.larpcity.xyz) PRs that the GitHub mirror does not have (matched by title): kind "fpr"
    gh_titles = {json.loads(l)["title"] for l in open(DB / "prs.jsonl")}
    fp = DB / "forgejo_prs.jsonl"
    for line in (open(fp) if fp.exists() else []):
        r = json.loads(line)
        if r["title"] in gh_titles:
            continue
        body = (r.get("body") or "")[:BODY]
        st = (f"Pull request #{r['number']} ({r['state']}{', merged' if r['merged'] else ''}) by {r['author']}\n"
              f"Title: {r['title']}\nLabels: {', '.join(r['labels']) or 'none'}\n\n{body}")
        yield "fpr", str(r["number"]), r["title"], st
    for line in open(DB / "fork_commits.jsonl"):
        r = json.loads(line)
        msg = r["message"][:BODY]
        yield "fork_commit", f"{r['fork']}@{r['sha']}", msg.splitlines()[0] if msg else "", \
            f"Commit {r['sha']} in fork {r['fork']} (not in upstream larp)\n\n{msg}"


def main():
    out = DB / "verdicts.jsonl"
    done = set()
    if out.exists() and not os.environ.get("FORCE"):
        done = {(j["kind"], j["id"]) for j in map(json.loads, open(out))}
    elif out.exists():
        out.unlink()
    limit = int(os.environ.get("LIMIT", 0))
    allw = [w for v in WORDS["want"].values() for w in v]
    alla = [w for v in WORDS["avoid"].values() for w in v]
    todo = [it for it in items() if (it[0], it[1]) not in done]
    if limit:
        todo = todo[:limit]

    def one(it):
        kind, id_, title, state = it
        v, c, p = ask(state)
        return {"kind": kind, "id": id_, "title": title, "verdict": v, "confidence": c, "p": p,
                "want_words": words_in(state, allw), "avoid_words": words_in(state, alla)}

    n = 0; t0 = time.time()
    with open(out, "a") as f, ThreadPoolExecutor(JOBS) as ex:
        for rec in ex.map(one, todo):
            f.write(json.dumps(rec) + "\n"); f.flush(); n += 1
            if n % 100 == 0:
                print(f"{n}/{len(todo)} done, {n/(time.time()-t0):.1f} a second", file=sys.stderr)
    print(f"{n} new verdicts in {time.time()-t0:.0f} s -> {out}", file=sys.stderr)


if __name__ == "__main__":
    main()
