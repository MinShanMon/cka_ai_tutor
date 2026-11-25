# cka-tutor: notes for Claude

This repo is a CKA tutor **and the user's knowledge base** (`kb/`). Every study question the user asks is answered KB-first and then saved. The format and layout are in [kb/README.md](kb/README.md).

## What counts as a study question

Anything the user asks about Kubernetes, kubectl, the CKA exam, the Linux and networking topics behind the labs, or a lab or mock task. That includes "why …", "how do I …", "what is …", "what's the difference …", and follow-ups during a lab.

Not study questions: repo maintenance ("add a script", "fix bootstrap"), lab-flow words ("done", "continue", "next", "check my progress"), and plain yes/no replies. Skip the KB for those.

## For every study question

1. **Look it up.** The `UserPromptSubmit` hook already ran `scripts/kb.sh search` on the prompt and added a `[KB lookup]` block. If the block is missing, or the user's words differ from the KB's, search yourself with the key terms: `scripts/kb.sh search <terms>`. Try the full resource name too (`configmap`, `networkpolicy`).
2. **Read** every listed entry that looks relevant before answering.
3. **Answer:**
   - **The KB answers it.** Answer from the entry. Open with `📚 From KB: kb/<domain>/<file>.md`. Don't re-research what the entry already settles, unless the fact is version-sensitive and the entry's `k8s:` is older than `K8S_EXAM_MINOR` in `scripts/versions.env`.
   - **The KB partly answers it.** Use the entry, and fill the gap from model knowledge or kubernetes.io. Open with `📚 From KB (+ 🧠 model for <the gap>)`.
   - **No match.** Answer from model knowledge. Check kubernetes.io (or gateway-api.sigs.k8s.io / helm.sh) with WebSearch/WebFetch when the fact is version-sensitive or you're not sure. When the local cluster is up (`KUBECONFIG=~/.kube/cka-lab`), prove commands with `--dry-run=client|server` or `k explain`. Open with `🧠 Not in KB yet: answered from model` (or `🌐 … from kubernetes.io`).
   - Chat style doesn't change: follow the tutoring rules (discovery path with `--help | grep` and `k explain`; see `.claude/skills/cka-continue/SKILL.md`). The KB entry itself can hold the full answer, because it is reference material, like `solution.md`.
4. **Save, in the same turn, after answering:**
   - **New:** `scripts/kb.sh new <domain> "<question>" "<tags>"` prints the new file's path. Then replace every template section with the answer you gave: short answer, how to find it, example, check, traps, related labs. Set `source:` and `refs:`. Delete a section only if it truly doesn't apply. Domains: `cluster-architecture`, `workloads-scheduling`, `services-networking`, `storage`, `troubleshooting`, `exam-tips`.
   - **Answered from an existing entry:** `scripts/kb.sh asked <file> "<the user's exact wording>"`.
   - **Entry corrected or extended:** edit it, bump `updated:`, add to `refs:`/`source:`, then run `scripts/kb.sh asked <file> "<wording>"`.
   - If `kb.sh new` warns about a similar entry that already covers the question, delete the new file and use `asked` on the old one instead.
   - End the reply with one line: `💾 KB: saved kb/…/x.md`, `💾 KB: updated kb/…/x.md` or `💾 KB: logged repeat in kb/…/x.md`.
5. If the user says an entry is wrong, fix the entry first, then answer.

One question → one entry. A message with several questions gets several entries. Never store kubeconfig contents, tokens, certificates or keys.

## Commits

The user wants KB changes committed automatically, with a meaningful message.
- **KB changes:** after saving, run `scripts/kb.sh commit`. It commits **only `kb/`** (other staged or modified files are left alone), with a message built from the entries, e.g. `kb(storage): add "What is a PV …"`. The `Stop` hook in `.claude/settings.json` runs `kb.sh commit --hook` at the end of every turn as a safety net, so nothing in `kb/` stays uncommitted. Mention the commit in the `💾 KB:` line.
- **Other repo changes** (scripts, labs, docs): when a piece of work is finished and checked, propose a commit with a message in the repo's style (imperative subject, e.g. `Add …`, `Fix …`), listing only the files that work touched. Never sweep in the user's unrelated work in progress (`git add -A` / `git commit -a` are off-limits). Commit on their yes.
- Don't push unless the user asks: the sandbox clones from GitHub, so remind them to push when new entries should reach it.

## Repo facts

- Exam version: `K8S_EXAM_MINOR` in `scripts/versions.env` (v1.37). Ingress and Gateway API labs use Traefik; Ingress-NGINX is retired.
- Scripts must run on macOS bash 3.2 and Linux bash, with only bash, awk, kubectl, curl and openssl (no jq needed).
- On the Mac, every Bash call that uses kubectl needs `export KUBECONFIG=~/.kube/cka-lab`.
