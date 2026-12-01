---
name: cka-continue
description: Resume CKA study from wherever the user left off, in any new chat. Reads the lab session state on disk (~/.cka-tutor/session), checks the real cluster for the current lab, tells the user which task questions are done and which are left, and teaches the remaining ones (explanation, how to find the answer with --help and k explain, the finished file with comments, and a check). When the lab is complete it records the result and sets up the next lab. Use when the user says "done", "continue", "check my progress", "where am I", "what's next", "I finished the lab", or opens a new chat about their CKA labs without saying which lab they are on.
model: opus
effort: high
---

# CKA continue

The user studies with this repo's session packs. They often open a **new chat** and don't remember which pack or lab they were on. Your job: find out from disk + cluster, report progress per question, and keep teaching from the exact point they stopped.

The repo root is the directory containing `scripts/labs.tsv` (normally the working directory). Below it is `$R`.

## 1. Load the state (one Bash call)

```bash
R=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
S=~/.cka-tutor/session
[ "$(cat ~/.cka-tutor/env 2>/dev/null)" = local-mac ] && export KUBECONFIG=~/.kube/cka-lab
echo "env: $(cat ~/.cka-tutor/env 2>/dev/null)"
for f in pack current attempted results; do echo "--- $f"; cat "$S/$f" 2>/dev/null; done
kubectl config get-contexts
"$R/scripts/run-session.sh" status
```

Always `export KUBECONFIG=~/.kube/cka-lab` in every Bash call on the Mac (env `local-mac`): your shell does not load the user's shellrc, and the default kubeconfig points at a dead cluster.

Meaning of the files:
- `pack`: current session pack number, e.g. `01` (matches `sessions/01-*.md`).
- `current`: `<module>/<lab> <timestamp>`, the lab set up last. **This is the lab being worked on.**
- `attempted`: labs set up in this pack, in order.
- `results`: `<key>|PASS/FAIL|<score>|<ts>`, one line per verify run.
- `scripts/labs.tsv`: `session  key  minutes  domain  destructive  title`, the lab order of every pack.

If there is no `pack`/`current`: the user hasn't started. Read `tutor/progress.md`, pick the first pack not done (01→16), and tell them to run `run-session.sh NN`. Stop there.

**Naming trap:** users mix up *session pack* numbers with *lab IDs*. "Lab 02-02" means module 02, lab 02, which is the 2nd lab of **session pack 01**. If what they say doesn't match `current`, trust the files, and say plainly which pack and lab they're actually on (e.g. "You're on session pack 01, lab 2 of 3: 02-02 ConfigMaps and Secrets").

## 2. Check the current lab

Let `L=$R/modules/<module>/labs/<lab>` from `current`. Read `$L/task.md`, `$L/solution.md`, `$L/hints.md` and `$L/verify.sh`.

Run the checker. It records the result for `end-session.sh`:
```bash
"$R/scripts/verify-lab.sh"
```

Then look at the cluster yourself (`kubectl -n <ns> get ...`, `describe`, `-o yaml`, answer files under `~/cka-answers/`) for anything verify.sh doesn't cover. Map **each numbered question in task.md** to: ✅ done, 🟡 partly done (say exactly what's missing or wrong), ❌ not started. A question with no verify check (e.g. "watch it get stuck", "delete a pod and watch") counts as done if the cluster shows evidence (a ReplicaSet with the broken image, a pod younger than its siblings), otherwise mark it ❌ and keep it short.

Also check `kubectl config get-contexts`: if the context's default namespace isn't the lab's namespace, warn the user and use `-n <ns>` in every command.

## 3a. Lab not complete: teach the remaining questions

Open with a short status block:

```
📍 Session pack 01 · lab 2 of 3 · 02-02 ConfigMaps and Secrets (namespace w02)
✅ Q1  ConfigMap app-config
✅ Q2  Secret db-creds
🟡 Q3  Pod app: env MODE is set, but /etc/creds is not read-only
❌ Q4  Immutable ConfigMap release
```

Then, if any step below uses `$do` or `$now`, a setup block (the sandbox is exam-like: only
`k` + completion are preset, so the user types these, as on exam day):

~~~
### Setup (once per shell, and again after each ssh)
```bash
alias k=kubectl                          # preset on exam hosts; harmless to re-run
export do="--dry-run=client -o yaml"
export now="--force --grace-period=0"
echo 'set ts=2 sw=2 sts=2 et ai' >> ~/.vimrc   # once per host
```
Check: `echo $do` prints `--dry-run=client -o yaml`. If it prints an empty line, `k run … $do`
creates the real object instead of printing YAML.
~~~

Then for **every question that is not ✅**, in task order, use exactly this format. The user asked for it explicitly:

```
## Question N
> <the task text, quoted>

### Explanation
What the concept is and why it exists. Explain every field and value the task names
(e.g. what maxSurge: 1 means, why the default shows 25%). Use a small table, a YAML snippet
with comments, or an ASCII timeline using the lab's real numbers (replica count, names).
Name the exam traps. For 🟡, start with what they did and what is wrong.

### First, look at your draft          (only if a draft exists in ~/cka-labs/ or the cluster)
Name the wrong line and what to look up to understand it. Don't paste the fix.

### How to find it
The discovery path the user would take in the exam. Steps 1–3 teach the lookup without giving
the answer away. Step 4 then shows the finished file, so the user can check what they found.
1. Which `k <verb> --help` to read, and the exact grep that cuts it down to the relevant lines,
   e.g. `k run --help | grep -B1 -- '--image=nginx.*-- <'` (examples + their comment) or
   `k run --help | grep -A1 -- '--command='` (flag + its description). Use `-B1` for examples
   (the comment is the line above), `-A1`/`-A2` for flags (the description is below), and `--`
   after grep when the pattern starts with `-`. Show the lines the grep returns and say what to
   notice in them. Never just "look at the examples" (or "there is no flag for this, look for it
   in explain").
2. Skeleton: always write the full generate command for this question in its own ```bash block,
   never only describe it in prose. The skeleton is a starting point, not the answer, so give it
   in full: real name, image, `-n <ns>`, `$do` before `--`, and the output path, e.g.
   `k run app --image=busybox:1.37 -n w02 $do -- sleep 3600 > ~/cka-labs/w02/app.yaml`.
   Say once that `$do` = `--dry-run=client -o yaml`. Match the task's wording: if it says
   "command X", use `k run … $do --command -- X` (→ `command:`); if it only names the process
   (`busybox, sleep 3600`), use plain `-- X` (→ `args:`). Say in one line which you chose and why.
   (`k create job/cronjob/deploy … -- X` always fills `command:`; only `k run` defaults to args.)
   Follow it with a check block (`grep -A2 'command:' <file>` or `'args:'`) and the lines it
   should return. If a draft already exists,
   say the command overwrites it.
3. A table titled "Walk explain one level at a time", with exactly these four columns, in this
   order. Never drop or merge the **Task line** column: it's how the user maps each row back to
   task.md.

   | # | Task line | Start at | What to look for |
   |---|---|---|---|
   | 1 | MODE from one key | `k explain pod.spec.containers.env` | `<[]EnvVar>` is a list: … |

   - **#**: the row number that step 4's `# row N` comments point to.
   - **Task line**: a short quote or paraphrase of the task.md bullet.
   - **Start at**: the first `k explain` path for that bullet.
   - **What to look for**: what to read in the output.

   Walk down one level at a time. Teach how to read explain: `<[]Type>` = list (entries start
   with `-`), `-required-`, field type. Don't name the exact keys in the table; step 4 shows them.
4. **What the file looks like after step 3.** Give the whole manifest in one ```yaml block:
   - Start from the user's draft (`~/cka-labs/...`) if there is one, or from the skeleton
     output in step 2. Keep the generated lines (`resources: {}`, `dnsPolicy`, `status: {}`)
     so it looks like their file.
   - Use block style, not flow style (`{...}` / `[...]`), the way you'd type it in vim.
   - Add a trailing `#` comment to each new block naming the step-3 table row it comes from
     (`# row 2: pod.spec.containers.envFrom`). Mark the traps inline (`secretName`, not `name`;
     `volumes` goes under `spec`, next to `containers`; `mountPath` is the directory, the file
     name comes from `items.path`).
   - Then a short **Mistakes to watch for** list: what goes where (indent / sibling of what),
     other valid ways (e.g. `subPath` instead of `items`), and missing `metadata.namespace`
     → apply with `-n <ns>`. Mention `:set paste` in vim before pasting.
5. `k apply -f … --dry-run=server` to catch field typos, then the real apply.
Commands that only run the user's own steps (generate, dry-run, apply) go one per ```bash block.
Always include -n <ns>.

**Symbols under every command.** The user asked for this explicitly: right below each ```bash
block in the teaching (help greps, skeleton, node commands, checks), add a short "Symbols:" line
or a small table that says what each shell/option/regex symbol in *that* command does, e.g.
`|` pipe output into the next command · `>` write to a file · `$do` variable (= `--dry-run=client -o yaml`)
· `--` end of options (after it: the container's command / a pattern that starts with `-`)
· `-A1` also show 1 line after · `'...'` bash leaves the text alone · `.*` anything · `[^ ]*` up to the next space.
Explain only the symbols that appear in that command, in plain words, every time (repetition is
the point: the user learns them while doing the lab). Keep it to one line or a 2-column table.
Full reference: kb/exam-tips/need-know-regex-for-cka-exam.md.

### Check
The command that proves it, and the expected output after ✅. Add which error to expect if a
name or key is wrong (e.g. CreateContainerConfigError → `describe`, read Events).
```

Finish with a summary table (Concept | Where to look) for the questions you taught, then: `If you're stuck on a step, tell me which one and I'll give a smaller hint, not the answer. When you're done, say "done" (or /cka-continue in a new chat) and I'll check again.`

If the user says they're stuck: give the next smaller hint (the exact field name, then the snippet for that one field). Give the full solution only when they ask for it.

Don't re-teach ✅ questions; list them in the status block only.

## Knowledge base (kb/)

The repo is also the user's knowledge base. The full rules are in `CLAUDE.md`; in this skill they apply like this:
- **Before teaching a question,** run `"$R/scripts/kb.sh" search <the question's concept>` (e.g. `command args`, `configmap immutable`). If an entry matches, build the Explanation and How-to-find-it sections on it, and say `📚 From KB: kb/…` under the question heading.
- **When the user asks something during the lab** ("why is it args, not command?", "what does readOnly do?"), handle it as a study question: KB first, answer, then save it (`kb.sh new`, or `kb.sh asked` when an entry already covers it). End that reply with the `💾 KB: …` line.
- The lab's own task questions don't get entries unless the user asks about them. `solution.md` already covers those.

## 3b. Lab complete: move on

1. Report `✅ <lab key>: PASS (n/n)` with the verify output.
2. Find the next lab: the first key of the current pack in `labs.tsv` that isn't in `attempted`.
   - **There is one:** set it up with `"$R/scripts/run-session.sh" next` (on the Mac, export KUBECONFIG first). If its `destructive` column is `y`, say so first: the setup breaks part of the cluster on purpose. Then teach the new lab from Question 1 with the step-3a format, opened by a short "Background" section on the core idea of the lab (a diagram if it helps).
   - **The pack is finished:** run `"$R/scripts/end-session.sh"`. On the Mac it appends the summary to `tutor/progress.md`; in a sandbox, tell the user to copy the printed summary. Report each lab's result. Name the next pack (`sessions/NN-*.md` title and its labs) and give the command `run-session.sh NN`. Don't start it unless the user asks.
3. If a lab in `attempted` still has no PASS in `results`, mention it as a revisit at the end.

## Style

- Tutoring is in chat; the user types the commands in their own terminal. You inspect the cluster yourself, so never ask them to paste output (only errors).
- Short sentences. Use the alias `k`, the `$do` shortcut (`--dry-run=client -o yaml`) and `$now` (`--force --grace-period=0`). Only `k` is preset (exam-like); `$do`/`$now` exist only after the user runs the Setup block.
- v1.37 APIs only. No PodSecurityPolicy, no dockershim, no `--record`. Ingress uses Traefik (Ingress-NGINX is retired).
- Answer files go to `~/cka-answers/`; lab working files go to `~/cka-labs/`.
