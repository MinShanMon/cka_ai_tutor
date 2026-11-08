# Ingress & Gateway API

**Pack 07 · 38 min of labs + ~4 min overhead = 42 min** (fits one 60-min sandbox)

The two north-south APIs, both on Traefik.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 07            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Ingress with an Ingress controller](../modules/03-services-networking/labs/06-ingress-traefik/task.md) | Networking | 18 | `run-lab.sh 03 06` → `verify-lab.sh 03 06` · `hint.sh 03 06 1` |
| 2 | [Gateway API: GatewayClass, Gateway, HTTPRoute](../modules/03-services-networking/labs/07-gateway-basics/task.md) | Networking | 20 | `run-lab.sh 03 07` → `verify-lab.sh 03 07` · `hint.sh 03 07 1` |

**Drill:** drills/yaml-from-scratch (6 min, end of session if time is left)

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
