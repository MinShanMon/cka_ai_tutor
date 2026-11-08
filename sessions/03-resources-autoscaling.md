# Resources & autoscaling

**Pack 03 · 45 min of labs + ~4 min overhead = 49 min** (fits one 60-min sandbox)

Requests, limits, quotas, HPA, and the batch controllers.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 03            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Requests/limits, LimitRange, ResourceQuota](../modules/02-workloads-scheduling/labs/07-resources-quota/task.md) | Workloads | 15 | `run-lab.sh 02 07` → `verify-lab.sh 02 07` · `hint.sh 02 07 1` |
| 2 | [HorizontalPodAutoscaler](../modules/02-workloads-scheduling/labs/08-hpa/task.md) | Workloads | 15 | `run-lab.sh 02 08` → `verify-lab.sh 02 08` · `hint.sh 02 08 1` |
| 3 | [DaemonSet, Job, CronJob](../modules/02-workloads-scheduling/labs/09-daemonset-jobs/task.md) | Workloads | 15 | `run-lab.sh 02 09` → `verify-lab.sh 02 09` · `hint.sh 02 09 1` |

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
