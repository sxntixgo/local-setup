# Tool preferences

Reach for the fastest tool that answers the question. Timings below were measured
on this machine against a 58k-line file; treat them as ratios, not absolutes.

## Search and navigation

Use the built-in tools before shelling out. `Grep` is ripgrep, `Glob` is a
native file walker, and both integrate with the permission UI and file links.

| Job | Use | Not |
|-----|-----|-----|
| Find text | `Grep` tool | `grep`/`rg` via Bash |
| Find files by name | `Glob` tool | `find`, `ls -R` |
| Read a file | `Read` tool | `cat` piped into anything |
| Find code by *structure* | `ast-grep --pattern` | multi-round regex guessing |
| Count matches | `rg -c` (~11ms) | `awk '/x/{n++}'` (~142ms) |

`ast-grep` is the one worth reaching for deliberately: use it when the target is
a syntactic shape rather than a string — call sites, function signatures, JSX
props, struct literals. `ast-grep --pattern 'func $NAME($$$) error' --lang go`
beats three rounds of regex.

## Text processing

macOS ships BSD `awk`/`sed`. Under Claude Code the shell puts GNU builds first
(see `zsh/.zshrc`), so GNU syntax works: `sed -i 's/a/b/'` with no argument,
`\+`, `sort --parallel`.

- Prefer `rg` over `awk`/`sed` for pure match/count/extract. It is 10x+ faster
  and already gitignore-aware.
- Use `awk` when you genuinely need field logic or accumulators.
- `sd 'find' 'replace'` over `sed` for literal substitutions — no escaping hell.
- `jq` for JSON. Fall back to `gojq` only on inputs large enough to notice.

## Data files

Use `duckdb` for anything tabular — CSV, TSV, JSON, Parquet. It queries files in
place with no import step and no pandas:

```bash
duckdb -c "SELECT status, count(*) FROM 'access.csv' GROUP BY 1 ORDER BY 2 DESC"
```

Reach for Python only when the work is genuinely procedural.

## Python

- `uv run script.py` to execute — it resolves and caches deps per script.
- `uv pip install` over `pip install`.
- `uv run --with requests script.py` for a one-off dep; do not create a venv by
  hand for a throwaway script.
- Python interpreter startup is ~50ms. For a one-line transform, a shell tool is
  faster than `python3 -c`.

## Repo-scale questions

- `tokei` for language/LOC breakdown, not `find | wc -l` pipelines.
- `git ls-files` to enumerate tracked files — Claude Code's own file index tries
  this before falling back to ripgrep.
- `hyperfine` when comparing two commands. Do not report timings from a single
  `time` run.

## Long-running work — never block on it

Measured across this machine's transcripts: 7.8 hours were spent inside
foreground `gh` poll loops and `sleep` calls, with the session frozen the whole
time. Waiting is not work. Nothing below makes CI faster — it stops the wait
from costing the session.

**The rule: if a command takes more than ~30s and nothing depends on its result
in this same turn, it does not run in the foreground.**

Pick the mechanism by how many notifications the job warrants:

**One notification** — "tell me when CI finishes", "tell me when the build is
done". Use Bash with `run_in_background: true` and a command that *exits* when
the condition is true. The harness re-invokes when it exits.

```bash
# Waits for the run to reach a terminal state, then exits. One notification.
# --exit-status makes a failed run a failed task, so the notification carries
# the verdict. -i 15 because the 3s default is needless API traffic.
gh run watch "$(gh run list --branch "$(git branch --show-current)" \
  --limit 1 --json databaseId --jq '.[0].databaseId')" --exit-status -i 15
```

**One notification per event, until a known end** — "report each check as it
lands, stop when the run completes". Use `Monitor` with a loop that emits lines
and then breaks:

```bash
prev=""
while true; do
  s=$(gh pr checks "$PR" --json name,bucket 2>/dev/null) || { sleep 30; continue; }
  cur=$(jq -r '.[] | select(.bucket!="pending") | "\(.name): \(.bucket)"' <<<"$s" | sort)
  comm -13 <(echo "$prev") <(echo "$cur")
  prev=$cur
  jq -e 'all(.[]; .bucket!="pending")' <<<"$s" >/dev/null && break
  sleep 30
done
```

Do not use an unbounded command (`tail -f`, `while true` with no `break`) when
one notification is wanted — it stays armed until timeout long after the event.

### Silence is not success

A watch that only matches the happy path looks identical to "still running" when
the job crashes. Before arming one, ask: *if this died right now, would my filter
emit anything?* If not, widen it.

```bash
# Wrong — silent on crash, hang, or OOM
tail -f run.log | grep --line-buffered "PASSED"

# Right — every terminal state you would act on
tail -f run.log | grep -E --line-buffered "PASSED|FAILED|Traceback|Error|Killed|OOM"
```

For poll loops, break on every terminal status (`success|failure|cancelled|
timed_out`), never on success alone.

### While it runs

Backgrounding only pays if the turn continues. Start the long job first, then do
the reviewing, reading, and editing that does not depend on its result. Do not
start a background task and then idle waiting for it — that is the foreground
path with extra steps.

## Do not use in the agent path

These are built for human eyes and cost real time or corrupt output when piped:

- `bat` — 18x slower than `cat` (~78ms vs ~4ms per call). Use `Read`, or `cat`.
- `eza`, `delta`, `fzf` — decorated or interactive; useless non-interactively.
- Anything that can invoke a pager. Pass `--no-pager` to `git`.
