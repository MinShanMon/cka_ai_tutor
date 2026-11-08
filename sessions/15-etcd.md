# etcd

**Pack 15 · 45 min of labs + ~4 min overhead = 49 min** (fits one 60-min sandbox)

Fix a broken etcd, then back it up and restore it.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 15            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Troubleshoot: failing etcd](../modules/05-troubleshooting/labs/14-etcd-failing/task.md) ⚠️ destructive | Troubleshooting | 20 | `run-lab.sh 05 14` → `verify-lab.sh 05 14` · `hint.sh 05 14 1` |
| 2 | [etcd backup and restore](../modules/01-cluster-architecture/labs/09-etcd-backup-restore/task.md) ⚠️ destructive | Cluster Arch | 25 | `run-lab.sh 01 09` → `verify-lab.sh 01 09` · `hint.sh 01 09 1` |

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
