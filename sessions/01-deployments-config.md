# Deployments & config

**Pack 01 · 36 min of labs + ~4 min overhead = 40 min** (fits one 60-min sandbox)

Warm up your kubectl speed, then the everyday workload objects.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 01            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Rolling updates and rollbacks](../modules/02-workloads-scheduling/labs/01-rolling-updates/task.md) | Workloads | 12 | `run-lab.sh 02 01` → `verify-lab.sh 02 01` · `hint.sh 02 01 1` |
| 2 | [ConfigMaps and Secrets](../modules/02-workloads-scheduling/labs/02-configmaps-secrets/task.md) | Workloads | 12 | `run-lab.sh 02 02` → `verify-lab.sh 02 02` · `hint.sh 02 02 1` |
| 3 | [Probes and self-healing](../modules/02-workloads-scheduling/labs/03-probes-selfhealing/task.md) | Workloads | 12 | `run-lab.sh 02 03` → `verify-lab.sh 02 03` · `hint.sh 02 03 1` |

**Drill:** drills/kubectl-speed (8 min, start of session)

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
