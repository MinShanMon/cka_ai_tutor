# Cluster plumbing

**Pack 10 · 44 min of labs + ~4 min overhead = 48 min** (fits one 60-min sandbox)

Node internals: CRI/CNI/CSI, prerequisites, joining nodes.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 10            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Extension interfaces: CNI, CSI, CRI](../modules/01-cluster-architecture/labs/06-extension-interfaces/task.md) | Cluster Arch | 12 | `run-lab.sh 01 06` → `verify-lab.sh 01 06` · `hint.sh 01 06 1` |
| 2 | [Node prerequisites and HA control plane](../modules/01-cluster-architecture/labs/07-infra-prep-ha/task.md) | Cluster Arch | 12 | `run-lab.sh 01 07` → `verify-lab.sh 01 07` · `hint.sh 01 07 1` |
| 3 | [kubeadm tokens and joining a node](../modules/01-cluster-architecture/labs/08-kubeadm-join/task.md) ⚠️ destructive | Cluster Arch | 20 | `run-lab.sh 01 08` → `verify-lab.sh 01 08` · `hint.sh 01 08 1` |

## Destructive labs
These break the cluster on purpose, which is why they run last. If you're stuck after the hints, run `reset-lab.sh <module> <lab>`.
Locally, `reset-lab.sh <module> <lab> --snapshot` restores the clean VM snapshot instead (about 3 minutes).

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
