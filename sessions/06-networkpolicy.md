# NetworkPolicy

**Pack 06 · 45 min of labs + ~4 min overhead = 49 min** (fits one 60-min sandbox)

Write policies, then debug someone else's.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 06            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [NetworkPolicy: default deny + allow](../modules/03-services-networking/labs/04-netpol-default-deny/task.md) | Networking | 15 | `run-lab.sh 03 04` → `verify-lab.sh 03 04` · `hint.sh 03 04 1` |
| 2 | [NetworkPolicy: namespace selectors and egress](../modules/03-services-networking/labs/05-netpol-selectors-egress/task.md) | Networking | 18 | `run-lab.sh 03 05` → `verify-lab.sh 03 05` · `hint.sh 03 05 1` |
| 3 | [Troubleshoot: NetworkPolicy blocking traffic](../modules/05-troubleshooting/labs/08-netpol-blocking/task.md) | Troubleshooting | 12 | `run-lab.sh 05 08` → `verify-lab.sh 05 08` · `hint.sh 05 08 1` |

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
