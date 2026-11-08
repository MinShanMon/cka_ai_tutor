# Troubleshoot apps I

**Pack 11 · 46 min of labs + ~4 min overhead = 50 min** (fits one 60-min sandbox)

Pending, CrashLoopBackOff, ImagePullBackOff, broken Services. Speed matters here.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 11            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Troubleshoot: Pending pods](../modules/05-troubleshooting/labs/01-pod-pending/task.md) | Troubleshooting | 12 | `run-lab.sh 05 01` → `verify-lab.sh 05 01` · `hint.sh 05 01 1` |
| 2 | [Troubleshoot: CrashLoopBackOff](../modules/05-troubleshooting/labs/02-crashloop/task.md) | Troubleshooting | 12 | `run-lab.sh 05 02` → `verify-lab.sh 05 02` · `hint.sh 05 02 1` |
| 3 | [Troubleshoot: ImagePullBackOff](../modules/05-troubleshooting/labs/03-imagepull/task.md) | Troubleshooting | 10 | `run-lab.sh 05 03` → `verify-lab.sh 05 03` · `hint.sh 05 03 1` |
| 4 | [Troubleshoot: Service with no endpoints](../modules/05-troubleshooting/labs/04-service-selector/task.md) | Troubleshooting | 12 | `run-lab.sh 05 04` → `verify-lab.sh 05 04` · `hint.sh 05 04 1` |

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
