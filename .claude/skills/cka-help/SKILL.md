---
name: cka-help
description: List the CKA study skills and explain each one (what it is for, when to use it, how to start it, and which model and effort it runs with). Use when the user types "/cka-help" (or "/cka-help <skill>" for one skill), or asks "what skills are there", "which skill should I use", "what model does /revision use". It also flags skills that have no model or effort set, recommends values, and adds them on the user's yes.
argument-hint: "[skill-name]"
model: haiku
effort: low
---

# CKA help

Explain the CKA skills: what each one is for and which model and effort it runs with. The data comes from each skill's frontmatter, read live, so a new or changed skill shows up without editing this file.

`$R` is the repo root (the directory containing `scripts/labs.tsv`).

## 1. Read the skills (one Bash call)

```bash
bash <<'EOF'
R=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
for f in "$R"/.claude/skills/*/SKILL.md "$HOME"/.claude/skills/cka-*/SKILL.md; do
  [ -f "$f" ] || continue
  case "$f" in "$R"/*) echo "=== repo ${f#$R/}" ;; *) echo "=== user ~/${f#$HOME/}" ;; esac
  awk 'NR==1 && $0=="---" {fm=1; next}
       fm && $0=="---" {exit}
       fm && /^(name|description|argument-hint|model|effort|context|agent|disable-model-invocation|user-invocable):/' "$f"
done
echo "=== session defaults"
echo "CLAUDE_CODE_EFFORT_LEVEL=${CLAUDE_CODE_EFFORT_LEVEL:-unset}"
grep -hE -B1 '"(model|effortLevel)"' "$HOME/.claude/settings.json" "$R/.claude/settings.json" "$R/.claude/settings.local.json" 2>/dev/null
EOF
```

- `repo` = `.claude/skills/` in this repo. It travels with git.
- `user` = `~/.claude/skills/cka-*`. It exists only on this Mac.
- Session defaults: `"model"` in settings.json is the session model. `modelSettings.<model id>.effortLevel` is the effort for that model. A model with no entry uses its own default (`medium` for the 5.5 models).

The argument is `$ARGUMENTS`. If it names a skill, go to step 3. Otherwise step 2.

## 2. Output: all skills

Use exactly this layout. One row per skill, repo skills first. Keep cells short.

````
# 🧭 CKA skills

| Skill | Use it for | Start it | Model | Effort |
|---|---|---|---|---|
| `/cka-continue` | Resume the current lab: check the cluster, mark each question ✅/🟡/❌, teach the rest, move to the next lab | `/cka-continue`, or say "done" / "continue" | opus | high |
| `/revision` | Short recap of a topic, a domain or a session pack: key points, commands, traps, self-test | `/revision taints` · `/revision storage` · `/revision session 01` · `/revision topics` | sonnet | medium |
| … | | | | |

## How model and effort apply
- **model** switches only when you type `/<skill>`, and only for that turn. When Claude picks the skill itself (you say "done"), your session model stays (yours: <session model>).
- **effort** applies for the rest of the turn the skill runs in. `CLAUDE_CODE_EFFORT_LEVEL` (<value>) overrides it.
- **Not set** = the session defaults: model <session model>, effort <session effort>.
- **Change it:** edit the `model:` / `effort:` lines in the skill's `SKILL.md` frontmatter. Values: model `haiku` · `sonnet` · `opus` · `inherit` (or a full model ID); effort `low` · `medium` · `high` · `xhigh` · `max` (which levels exist depends on the model).

## ⚠️ Missing settings
| Skill | Missing | Recommended | Why |
|---|---|---|---|
| cka-networking-tutor (user) | model, effort | opus · high | teaches concepts that must be exact (iptables, CNI, DNS) |

Add these? (yes / no)
````

Rules:
- **Use it for:** one line from the skill's `description`, ≤ 20 words. **Start it:** the `/name` form with `argument-hint`, plus the phrases that trigger it when the description lists them.
- Mark user-level skills with `(user)` after the name. A skill with `user-invocable: false` has no `/name`: say "Claude picks it" in *Start it*.
- Model or effort not set: write `⚠️ not set` in the cell and give it a row in **Missing settings**. If nothing is missing, replace that whole section with `✅ Every skill sets model and effort.`
- Fill `<session model>`, `<session effort>` and `<value>` from the Bash output.

Pick the recommendation from the skill's job:

| Skill's job | model | effort |
|---|---|---|
| Teaching, checking a cluster, writing YAML, many steps | opus | high |
| Reading repo files and summarizing them in a fixed format | sonnet | medium |
| Listing or looking things up, little reasoning | haiku | low |

## 3. Output: one skill (`/cka-help <skill>`)

Read that skill's whole `SKILL.md`, then answer with:

```
# 🧭 /<skill>
**What it does:** 2–3 lines.
**Use it when:** the phrases or situations, as a short list.
**Start it:** 1–3 example commands.
**Reads / changes:** files it reads; whether it touches the cluster, ~/.cka-tutor, kb/ or tutor/progress.md.
**Model · effort:** <model> · <effort>, and one line on why (or ⚠️ not set + recommendation).
```

If no skill matches the name, list the skill names and stop.

## 4. Adding missing settings (only on the user's yes)

- Add `model: <value>` and `effort: <value>` as the last lines of the frontmatter, just above the closing `---`. Change nothing else.
- Run step 1 again and show the updated rows.
- A **repo** skill change is a repo change: propose a commit per `CLAUDE.md` (e.g. `Set model and effort for <skill>`, only that file). A **user** skill is outside git: say it applies on this Mac only.

## Style

- Read-only until the user says yes in step 4. Never touch the cluster.
- This is not a study question: no KB lookup, no KB entry.
- Short lines. No recap after the table.
