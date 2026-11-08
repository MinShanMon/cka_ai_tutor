# Troubleshoot nodes

**Pack 13 · 45 min of labs + ~4 min overhead = 49 min** (fits one 60-min sandbox)

Logs on every layer, then broken nodes.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 13            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Container output streams: logs, crictl, journalctl](../modules/05-troubleshooting/labs/09-logs-streams/task.md) | Troubleshooting | 12 | `run-lab.sh 05 09` → `verify-lab.sh 05 09` · `hint.sh 05 09 1` |
| 2 | [Troubleshoot: node NotReady](../modules/05-troubleshooting/labs/10-node-notready/task.md) ⚠️ destructive | Troubleshooting | 15 | `run-lab.sh 05 10` → `verify-lab.sh 05 10` · `hint.sh 05 10 1` |
| 3 | [Troubleshoot: broken kubelet configuration](../modules/05-troubleshooting/labs/11-kubelet-config/task.md) ⚠️ destructive | Troubleshooting | 18 | `run-lab.sh 05 11` → `verify-lab.sh 05 11` · `hint.sh 05 11 1` |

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
