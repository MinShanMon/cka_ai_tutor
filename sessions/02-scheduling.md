# Scheduling

**Pack 02 · 42 min of labs + ~4 min overhead = 46 min** (fits one 60-min sandbox)

Get pods onto exactly the nodes you want, and make the kubelet run pods on its own.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 02            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [nodeSelector, node affinity, pod anti-affinity](../modules/02-workloads-scheduling/labs/04-node-affinity/task.md) | Workloads | 15 | `run-lab.sh 02 04` → `verify-lab.sh 02 04` · `hint.sh 02 04 1` |
| 2 | [Taints, tolerations, PriorityClass](../modules/02-workloads-scheduling/labs/05-taints-priority/task.md) | Workloads | 15 | `run-lab.sh 02 05` → `verify-lab.sh 02 05` · `hint.sh 02 05 1` |
| 3 | [Static pods](../modules/02-workloads-scheduling/labs/06-static-pods/task.md) | Workloads | 12 | `run-lab.sh 02 06` → `verify-lab.sh 02 06` · `hint.sh 02 06 1` |

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
