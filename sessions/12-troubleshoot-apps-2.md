# Troubleshoot apps II

**Pack 12 · 39 min of labs + ~4 min overhead = 43 min** (fits one 60-min sandbox)

Quotas, metrics, and DNS (DNS is cluster-wide, so it goes last).

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 12            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Troubleshoot: quota and resource exhaustion](../modules/05-troubleshooting/labs/06-resource-exhaustion/task.md) | Troubleshooting | 12 | `run-lab.sh 05 06` → `verify-lab.sh 05 06` · `hint.sh 05 06 1` |
| 2 | [Monitor resources: metrics-server and kubectl top](../modules/05-troubleshooting/labs/07-metrics-top/task.md) | Troubleshooting | 12 | `run-lab.sh 05 07` → `verify-lab.sh 05 07` · `hint.sh 05 07 1` |
| 3 | [Troubleshoot: DNS failures](../modules/05-troubleshooting/labs/05-dns-failure/task.md) ⚠️ destructive | Troubleshooting | 15 | `run-lab.sh 05 05` → `verify-lab.sh 05 05` · `hint.sh 05 05 1` |

**Drill:** drills/kubectl-speed round 2 (6 min, if time is left)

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
