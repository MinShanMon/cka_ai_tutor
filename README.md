# cka-tutor

A self-paced tutor, lab set and exam simulator for the **Certified Kubernetes Administrator (CKA)** exam. It targets **Kubernetes v1.37**, the exam version verified on 2026-11-08 (see [docs/exam-facts.md](docs/exam-facts.md)).

- **45 hands-on labs** across the 5 exam domains. Each has `setup.sh`, `task.md`, 3-level `hints.md`, `solution.md` and a `verify.sh` that checks real cluster state.
- **16 session packs** of at most 50 minutes each. One pack fits one 1-hour sandbox.
- **3 sprint mocks** (50 min) and **3 split mocks** (2 × 55 min, or 2 h in one go locally). They're graded automatically with partial credit; the pass mark is 66%.
- **An AI tutor prompt** that reads your progress log and plans your next session with spaced repetition.
- **A knowledge base** ([kb/](kb/README.md)): every question you ask Claude here is saved, one entry per question, and checked first the next time you ask. Search it from any shell with `kb.sh search <words>`.
- **Two environments, with the same labs in both:**
  - a local kubeadm cluster on Apple Silicon (`local-lab/`)
  - any 1-hour online kubeadm sandbox

| Domain | Weight | Labs | Module |
|---|---|---|---|
| Troubleshooting | 30% | 14 | [modules/05-troubleshooting](modules/05-troubleshooting/README.md) |
| Cluster Architecture, Installation & Configuration | 25% | 11 | [modules/01-cluster-architecture](modules/01-cluster-architecture/README.md) |
| Services & Networking | 20% | 8 | [modules/03-services-networking](modules/03-services-networking/README.md) |
| Workloads & Scheduling | 15% | 9 | [modules/02-workloads-scheduling](modules/02-workloads-scheduling/README.md) |
| Storage | 10% | 3 | [modules/04-storage](modules/04-storage/README.md) |

## Quick start: online sandbox (1 hour, wiped afterwards)

Paste this one line:
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
```

Bootstrap takes under 2 minutes. It:
- detects the environment, nodes, contexts, architecture and Kubernetes version
- sets up `alias k` and completion only, like the exam hosts. You type `$do`, `$now` and the vim settings yourself each session (see [exam-day tactics](docs/exam-day-tactics.md)), so the habit is ready on exam day
- starts a timer that warns at minutes 45 and 55
- drops you into a shell with all of that loaded

Then run:
```bash
run-session.sh 01        # session pack 01: sets up its first lab and shows the task
verify-lab.sh            # check the lab you're on
hint.sh 02 01 1          # hint level 1 for module 02 lab 01
run-session.sh next      # next lab in the pack
end-session.sh           # BEFORE minute 55: copy the summary into tutor/progress.md on your Mac
```

## Quick start: local lab (Mac, Apple Silicon)

```bash
cd local-lab && ./up.sh                 # 3 Ubuntu VMs, kubeadm, Calico, metrics-server, local-path
./snapshot.sh                            # save the clean state
export KUBECONFIG=~/.kube/cka-lab
cd .. && ./bootstrap.sh && run-session.sh 01
```

The full guide is in [local-lab/README.md](local-lab/README.md). Locally, `end-session.sh` adds its summary to `tutor/progress.md` by itself, and `reset-lab.sh <m> <l> --snapshot` restores the clean VMs.

## Layout

```
bootstrap.sh            env detection + exam shell setup + timer
scripts/                run-lab, verify-lab, hint, reset-lab, run-session, end-session, timer,
                        start-mock, mock-task, score-mock, node-exec, check-images, test-all-labs, kb
scripts/components/     pinned, arch-aware installers (metrics-server, local-path, Traefik + Gateway API,
                        Helm, cert-manager, etcdctl/etcdutl/crictl)
modules/NN-*/           README (concepts + Mermaid + docs links), cheatsheet, quiz, labs/NN-*/
sessions/NN-*.md        session packs (≤ 50 min)
drills/                 kubectl-speed, yaml-from-scratch
mock-exams/             sprints, split mocks, solutions/ (separate), lib/ (task engine)
tutor/                  TUTOR_PROMPT.md, progress.md
kb/                     knowledge base: one entry per question asked, INDEX.md, _template.md (scripts/kb.sh)
CLAUDE.md               KB-first rules for Claude Code (+ .claude/settings.json UserPromptSubmit hook)
docs/                   exam facts, 4- and 8-week plans, exam-day tactics, docs navigation
local-lab/              Mac environment (Multipass / Lima)
```

## Design rules

- **Every lab is self-contained.** Its setup creates everything it needs, is idempotent, and runs in under 2 minutes.
- **Task lines are written like CKA tasks.** Each line stands on its own and names everything you need to type: the kind and name, the namespace (in the `## Task (namespace …)` heading or on the line), the image and command for any pod (even one that is meant to be rejected), and every value that `verify.sh` checks. Don't hide a trap in vague wording. Traps come from the cluster (an existing quota, a taint) and get explained in the hints. An answer-file line says exactly what to write ("one word: `LimitRange` or `ResourceQuota`", "the value as `kubectl describe` shows it"), and its wording must match the real output on the exam version (e.g. don't ask for "the word in the error" if the error doesn't contain it).
- **Destructive labs** (kubelet, static pods, etcd, upgrade) run last in their pack and come with a `reset.sh`.
- **Every image is multi-arch** (amd64 + arm64). `./scripts/check-images.sh` verifies the whole list in `scripts/images.txt`.
- **Downloaded binaries** (helm, etcdctl, crictl, kustomize) pick their architecture with `uname -m`, on the machine that runs them.
- **Node access** goes through `scripts/node-exec.sh <node> '<cmd>'`: `multipass exec` / `limactl shell` on the Mac, `ssh` in the sandbox.
- **Only APIs current in v1.37.** No PodSecurityPolicy, no dockershim. Ingress-NGINX was retired in March 2026, so the Ingress and Gateway API labs use **Traefik**.
- **Scripts run on macOS bash 3.2 and on Linux bash**, using only bash, kubectl, curl and openssl. jq isn't required.

## Answer files

Exam-style "write X to a file" answers go to `~/cka-answers/` on the machine where you run kubectl. Labs that say so write to `/root/cka-answers/` **on the node** instead. Lab working files (CSR keys, Kustomize dirs) go to `~/cka-labs/`.
