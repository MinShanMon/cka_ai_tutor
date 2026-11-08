# Upgrade

**Pack 16 · 40 min of labs + ~4 min overhead = 44 min** (fits one 60-min sandbox)

Node maintenance and a full kubeadm upgrade.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 16            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Node maintenance: cordon, drain, uncordon](../modules/01-cluster-architecture/labs/10-node-maintenance/task.md) | Cluster Arch | 10 | `run-lab.sh 01 10` → `verify-lab.sh 01 10` · `hint.sh 01 10 1` |
| 2 | [kubeadm cluster upgrade](../modules/01-cluster-architecture/labs/11-kubeadm-upgrade/task.md) ⚠️ destructive | Cluster Arch | 30 | `run-lab.sh 01 11` → `verify-lab.sh 01 11` · `hint.sh 01 11 1` |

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
