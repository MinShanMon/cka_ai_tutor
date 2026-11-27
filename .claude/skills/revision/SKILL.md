---
name: revision
description: Quick revision sheet for one CKA session pack. When the user types "/revision session 01" (or "/revision 01", "/revision" for the current pack), list every concept and every CLI command of that pack's labs in short form, with no long explanations. It covers the core concepts, the commands per task question, the YAML fields to remember, the exam traps, the user's own KB questions for those labs and a short self-test. It is read-only and never sets up labs or touches the cluster.
argument-hint: session <NN>
model: sonnet
effort: medium
---

# CKA revision

The user wants a **fast recap** of a session pack they have studied: every concept and every command, short. **No detailed explanations**: one line per concept, a short `#` comment per command. They can ask a follow-up if a line is unclear.

`$R` is the repo root (the directory containing `scripts/labs.tsv`).

## 1. Pick the pack

The argument is `$ARGUMENTS`. Take the first 1–2 digit number in it and zero-pad it (`session 1`, `s01`, `01` and `1` all mean `01`).
- **No number:** use the current pack from `~/.cka-tutor/session/pack`. If that file doesn't exist, ask which session (01–16) and stop.
- **Number outside 01–16:** say the packs are 01–16 and list their titles (`ls $R/sessions`). Stop.

## 2. Gather the material (one Bash call)

```bash
R=$(git rev-parse --show-toplevel 2>/dev/null || pwd); N=01   # the pack from step 1
cat "$R"/sessions/$N-*.md
awk -F'\t' -v n="$N" '$1==n && !seen[$2]++ {print $2"\t"$3"\t"$6}' "$R/scripts/labs.tsv"
for k in $(awk -F'\t' -v n="$N" '$1==n && !seen[$2]++ {print $2}' "$R/scripts/labs.tsv"); do
  L="$R/modules/${k%%/*}/labs/${k#*/}"
  for f in task.md solution.md hints.md; do echo "===== $k/$f"; cat "$L/$f"; done
done
cat ~/.cka-tutor/session/results 2>/dev/null
```

Then:
- Read the `cheatsheet.md` of each module used in the pack. Take only the lines that belong to these labs.
- Find the user's own KB entries for these labs: `grep -rl "<lab id, e.g. 02-01>\|<lab dir name>" "$R/kb"` for each lab, plus `"$R/scripts/kb.sh" search <the lab's main concepts>`. Keep each entry's `question` and `times_asked`.
- Look up past results for these labs in `~/.cka-tutor/session/results` (`<key>|PASS/FAIL|<score>|<epoch>`, one line per verify run) and `tutor/progress.md`. For each lab, take the **last** result and the number of runs.

**Source of truth:** the commands come from `solution.md` and the YAML fields from `hints.md`. Don't invent commands. If a solution uses a long one-line JSON patch, show the exam-friendly form (`k edit` plus the YAML fields to add) as well.

Never run setup, verify, reset or any kubectl command that changes the cluster. This skill is read-only.

## 3. Output format

Use exactly this layout. Keep every line short.

````
# 🔁 Revision · Session 01: <title from sessions/NN-*.md>
Labs: 02-01 Rolling updates · 02-02 ConfigMaps and Secrets · 02-03 Probes   (results: 02-01 ✅ 1st try · 02-02 ✅ after 15 runs · 02-03 – not done)

## 02-01 · Rolling updates and rollbacks

**Concepts**
- Deployment → ReplicaSet → Pods: each pod-template change = new ReplicaSet = new revision
- maxSurge = extra pods allowed · maxUnavailable = missing pods allowed · `1/0` = never lose capacity
- (one line each, 4–8 bullets)

**CLI by question**
| Q | Task | Command |
|---|---|---|
| 1 | strategy 1/0 | `k -n w01 patch deploy web -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'` |
| 2 | new image + cause | `k -n w01 set image deploy/web nginx=nginx:1.31-alpine` then `k -n w01 annotate deploy/web kubernetes.io/change-cause="upgrade to 1.31" --overwrite` |
| … | | |

**YAML to remember** (only if the lab needs hand-written YAML; block style, the minimal fields only, a `#` comment on the lines that matter)

**Traps**
- Rollback renumbers: restored revision 2 becomes 4
- (2–4 bullets, the ones that cost points)

**Find it fast:** `k explain deploy.spec.strategy.rollingUpdate` · `k rollout --help` · docs: Deployments → Rolling back

(repeat for each lab)

## 📚 Your KB questions for this session
| Question | Asked | Entry |
|---|---|---|
| env vs envFrom … | 6× | kb/workloads-scheduling/env-vs-envfrom.md |
(sorted by times_asked, highest first. If there are none, write "None yet.")

## ⚡ Quick self-test
5 short questions from the modules' quiz.md for these labs, one line each, no answers.
Then: "Reply with your answers and I'll check them."
````

Rules:
- **Concepts:** one line each, ≤ 20 words, no paragraphs. Use `·`, `=` and `→` to keep it tight.
- **CLI table:** one row per numbered question in `task.md`. Use the alias `k` and always `-n <ns>`. A question with no command (e.g. "watch it get stuck") gets the command that shows the effect (`k -n w01 get pods`). When several commands are needed, put them in one cell separated by "then".
- **Weak spots:** if a lab's last result is FAIL, or it needed 3+ verify runs to pass, or one of its KB entries was asked ≥ 3 times, put ⚠️ on its heading and ask about it first in the self-test.
- After the self-test, nothing else: no recap, no "let me know".

## 4. Follow-ups

- **The user answers the self-test:** mark each answer ✅/❌ with a one-line correction. For each ❌, name the lab to redo (`run-lab.sh M L`).
- **The user asks "why" about a line:** that's a study question. Follow CLAUDE.md (KB first, answer, save).
- `/revision` doesn't create KB entries itself; it only reads them.
