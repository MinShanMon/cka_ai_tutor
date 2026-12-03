---
name: revision
description: Quick CKA revision sheets in short form, with no long explanations. "/revision <topic>" (e.g. "/revision taints", "/revision netpol", "/revision etcd backup") recaps one concept from the user's repo material and KB, with key points, commands, YAML, traps, where to find it and a short self-test. "/revision storage" (a domain name) recaps a whole exam domain, "/revision session 01" recaps one session pack's labs, and "/revision topics" lists everything there is to revise with weak spots marked. Use when the user says they forgot a topic, wants to revise, recap or refresh it, or asks for a quick summary of something they already studied. It is read-only and never sets up labs or touches the cluster.
argument-hint: "<topic> | <domain> | session <NN> | topics"
model: sonnet
effort: medium
---

# CKA revision

The user has already studied the CKA material and wants a **fast recap**, not a re-teach. **No detailed explanations**: one line per concept, a short `#` comment per command. They can ask a follow-up if a line is unclear.

`$R` is the repo root (the directory containing `scripts/labs.tsv`).

## 1. Pick the mode

The argument is `$ARGUMENTS`.

| Argument | Mode |
|---|---|
| A 1–2 digit number, alone or after `session` / `pack` / `s` (`session 1`, `s01`, `01`) | **Session**, step 4. Zero-pad it: `1` → `01` |
| `topics`, `list`, `menu` | **Topics menu**, step 5 |
| A domain: `cluster` / `cluster-architecture`, `workloads` / `workloads-scheduling`, `networking` / `services-networking`, `storage`, `troubleshooting`, or `module NN` / `domain NN` | **Domain**, step 3 |
| Anything else (`taints`, `netpol`, `pv pvc`, `etcd backup`, `rbac`, `coredns`, `drain`) | **Topic**, step 2 |
| Nothing | **Session** for the current pack in `~/.cka-tutor/session/pack`. No pack file → **Topics menu** |

- Several topics separated by commas (`taints, affinity`): one topic sheet each (at most 3), then one shared self-test.
- `scheduling` alone is a topic (taints, affinity, nodeSelector), not the whole 02 domain.
- Session number outside 01–16: say the packs are 01–16, list their titles (`ls $R/sessions`) and stop.

**Weak spot** (all modes): a lab whose **last** result is FAIL, or that needed 3+ verify runs to pass, or a KB entry with `times_asked` ≥ 3. Mark it ⚠️ and ask about it first in the self-test.

## 2. Topic mode

### 2a. Gather (one Bash call)

Set `T` to a lowercase extended regex: the user's words plus the full resource names and common aliases. Set `W` to the same topic as plain words for the KB search. Examples:

- `taints` → T=`taint|toleration` · W=`taint toleration`
- `netpol` → T=`networkpolic|network polic|netpol` · W=`networkpolicy netpol`
- `pv pvc` → T=`persistentvolume|pvc|reclaim|access mode` · W=`pv pvc persistentvolume`
- `etcd backup` → T=`etcd` · W=`etcd snapshot backup restore`
- `rbac` → T=`rbac|rolebinding|clusterrole|can-i` · W=`rbac role rolebinding clusterrole`

```bash
bash <<'EOF'
R=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
T='taint|toleration'      # topic regex (lowercase ERE)
W='taint toleration'      # topic words for the KB search
echo "=== labs"
awk -F'\t' -v t="$T" 'NR>1 && tolower($6) ~ t && !seen[$2]++ {print $1"\t"$2"\t"$6}' "$R/scripts/labs.tsv"
echo "=== files"
grep -rilE "$T" "$R"/modules/*/README.md "$R"/modules/*/cheatsheet.md "$R"/modules/*/quiz.md \
  "$R"/modules/*/labs/*/task.md "$R"/modules/*/labs/*/solution.md "$R"/docs \
  "$R"/mock-exams/*/questions.md "$R"/mock-exams/*/*/questions.md \
  "$HOME"/.claude/skills/cka-networking-tutor/references 2>/dev/null | sed "s|^$R/||; s|^$HOME/|~/|"
echo "=== kb"
"$R/scripts/kb.sh" search $W
echo "=== results"
cat ~/.cka-tutor/session/results 2>/dev/null
EOF
```

A lab title can miss the topic while its files mention it: a lab is related when its `task.md` or `solution.md` is in the file list too.

### 2b. Read only what matches

- **Related labs:** read their `solution.md` and `hints.md`. They are the source of truth for commands and YAML fields.
- **Module README, cheatsheet, quiz:** only the matching part, e.g. `grep -n -iE -B2 -A8 "$T" <file>`.
- **KB:** read the 1–3 entries that are really about this topic. They are the user's own questions, so their points belong on the sheet: these are the things the user found hard.
- **`docs/docs-navigation.md`:** the docs page and search term for *Find it fast*.
- **Networking topics:** the matching section of `~/.claude/skills/cka-networking-tutor/references/*.md`, if it exists.
- **Mock exams:** note which mock or sprint task uses the topic (`mock-02 part A · task 9`) for *Practise it*. `grep -n -iE "^## Task|$T" <questions.md>` shows the task heading above each match. Don't copy their solutions.
- **Nothing found anywhere:** build the sheet from model knowledge for v1.37 and write `🧠 not in your repo material` on the *Sources* line. If the cluster is up, you may check field paths with `k explain` (read-only).
- **Topic too broad** (`pod`, `kubectl`, `yaml`): offer 3–5 narrower topics from the lab titles, or the domain sheet, and stop.

### 2c. Output format

Use exactly this layout. Keep every line short. Drop an optional section when it doesn't apply.

````
# 🔁 Revision · Taints and tolerations
Sources: 02 cheatsheet · lab 02-05 · KB 1 entry (6× ⚠️) · docs-navigation

**In one line:** taint on a node repels pods · toleration on a pod lets it ignore that taint · it never attracts

**Key points**
- Effects: `NoSchedule` = new pods only · `PreferNoSchedule` = soft · `NoExecute` = also evicts running pods
- (4–8 bullets, ≤ 20 words each)

**Commands**
| Do | Command |
|---|---|
| add a taint | `k taint node <node> dedicated=gpu:NoSchedule` |
| remove it | `k taint node <node> dedicated=gpu:NoSchedule-` |
| see taints | `k describe node <node> \| grep -A3 Taints` |

**YAML to remember** (optional: only if the topic needs hand-written YAML. Block style, the minimal fields, a `#` comment on the lines that matter)

**Compare** (optional: only when the topic is often mixed up with a neighbour, 2–4 rows)
| | taint + toleration | nodeSelector / node affinity |
|---|---|---|
| set on | node + pod | pod |
| effect | repels · toleration allows | attracts |

**Traps**
- (2–4 bullets, the ones that cost points)

**Find it fast:** `k explain pod.spec.tolerations` · `k taint --help | grep -A12 Examples:` · docs: search `taint`

**Practise it:** lab 02-05 (`run-lab.sh 02 05`, ✅ PASS) · mock-02 part A · task 9

**Your KB:** How do taints and tolerations work …? (6×) → kb/workloads-scheduling/taints-tolerations-….md

## ⚡ Quick self-test
3–5 short questions, one line each, no answers. Weak spots first.
Then: "Reply with your answers and I'll check them."
````

Rules:
- Commands come from `solution.md` and the cheatsheets when they cover the topic. Don't invent flags.
- Use placeholders (`<node>`, `<ns>`) rather than one lab's names, since this is a concept sheet.
- *Key points*, *Commands*, *Traps* and the self-test are always there. *YAML*, *Compare*, *Practise it* and *Your KB* appear only when there is something to put in them.

## 3. Domain mode

Module from the name: `01-cluster-architecture`, `02-workloads-scheduling`, `03-services-networking`, `04-storage`, `05-troubleshooting`.

### 3a. Gather (one Bash call)

```bash
bash <<'EOF'
R=$(git rev-parse --show-toplevel 2>/dev/null || pwd); M=04-storage   # the module
cat "$R/modules/$M/README.md" "$R/modules/$M/cheatsheet.md" "$R/modules/$M/quiz.md"
awk -F'\t' -v m="$M/" 'NR>1 && index($2, m)==1 && !seen[$2]++ {print $1"\t"$2"\t"$6}' "$R/scripts/labs.tsv"
for L in "$R/modules/$M"/labs/*/; do echo "===== ${L#$R/}"; cat "$L/solution.md"; done
echo "=== kb"
awk -v d="## ${M#*-}" '$0==d {f=1; next} /^## / {f=0} f' "$R/kb/INDEX.md"
echo "=== results"
cat ~/.cka-tutor/session/results 2>/dev/null
EOF
```

### 3b. Output format

````
# 🔁 Revision · Storage (10% of the exam)
Labs: 04-01 ✅ · 04-02 ✅ · 04-03 –   ·   KB: 2 entries

## PV and PVC: access modes, reclaim policy   (lab 04-01 ✅)
- PV = cluster-scoped disk · PVC = namespaced request · bound 1:1 by class, size, access mode
- (3–5 concept bullets, ≤ 20 words each)
- `k get pv,pvc -n <ns>`   # STATUS Bound?   (2–4 commands, one per bullet)
- ⚠️ Trap: (one line)

(repeat for each lab of the module, in labs.tsv order)

## 📚 Your KB questions in this domain
| Question | Asked | Entry |
|---|---|---|
(sorted by times asked, highest first. If there are none, write "None yet.")

## ⚡ Quick self-test
5 short questions from the module's quiz.md, weak spots first, no answers.
Then: "Reply with your answers and I'll check them."
````

## 4. Session mode

### 4a. Gather (one Bash call)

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

### 4b. Output format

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
- **CLI table:** one row per numbered question in `task.md`. Use the alias `k` and always `-n <ns>`. A question with no command (e.g. "watch it get stuck") gets the command that shows the effect (`k -n w01 get pods`). When several commands are needed, put them in one cell separated by "then".
- Put ⚠️ on the heading of each weak-spot lab.

## 5. Topics menu

### 5a. Gather (one Bash call)

```bash
bash <<'EOF'
R=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
grep -h '^# ' "$R"/modules/*/README.md
awk -F'\t' 'NR>1 && !seen[$2]++ {print $2"\t"$6}' "$R/scripts/labs.tsv"
echo "=== kb (times asked, question)"
grep -E '^\| \[' "$R/kb/INDEX.md" | awk -F'|' '{print $4"\t"$2}'
echo "=== results"
cat ~/.cka-tutor/session/results 2>/dev/null
EOF
```

### 5b. Output format

````
# 🗂️ What to revise
**01 Cluster architecture · 25%**  RBAC · ServiceAccounts + ClusterRoles · CRDs/operators · Helm · Kustomize · CNI/CSI/CRI · HA prep · kubeadm join · etcd backup · drain · kubeadm upgrade
**02 Workloads & scheduling · 15%**  rolling updates ✅ · ConfigMaps/Secrets ⚠️ · probes · affinity · taints ⚠️ · …
**03 Services & networking · 20%**  …
**04 Storage · 10%**  …
**05 Troubleshooting · 30%**  …

⚠️ weak spot · ✅ lab passed
Start with: `/revision <a ⚠️ topic>` · a whole domain: `/revision storage` · one pack: `/revision session 02`
````

Short topic names from the lab titles, in labs.tsv order. Mark a topic ⚠️ when its lab is a weak spot or a KB entry about it was asked ≥ 3 times.

## 6. Follow-ups

- **The user answers the self-test:** mark each answer ✅/❌ with a one-line correction. For each ❌, name what to redo: the lab (`run-lab.sh M L`) or `/revision <topic>`.
- **"more on X"** about one line: go one level deeper on that line only, still short.
- **The user asks "why" or "what" about a line:** that's a study question. Follow CLAUDE.md (KB first, answer, save).
- `/revision` itself is not a study question. It reads KB entries but never creates them.

## Rules (all modes)

- Short: one line per concept, ≤ 20 words. Use `·`, `=` and `→` to keep it tight. No paragraphs, no intro, no recap after the self-test.
- Alias `k`, and `-n <ns>` on namespaced commands. v1.37 APIs only. No PodSecurityPolicy, no dockershim, no `--record`. Ingress uses Traefik (Ingress-NGINX is retired).
- Read-only: never run setup, verify, reset or any kubectl command that changes the cluster. `k explain` and `k get` are fine.
