# Gateway routing + Helm/Kustomize

**Pack 08 · 45 min of labs + ~4 min overhead = 49 min** (fits one 60-min sandbox)

Advanced HTTPRoute, then installing components with Helm and Kustomize.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 08            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Gateway API: matching, traffic split, Ingress migration](../modules/03-services-networking/labs/08-gateway-routing/task.md) | Networking | 18 | `run-lab.sh 03 08` → `verify-lab.sh 03 08` · `hint.sh 03 08 1` |
| 2 | [Helm: install and configure a component](../modules/01-cluster-architecture/labs/04-helm/task.md) | Cluster Arch | 15 | `run-lab.sh 01 04` → `verify-lab.sh 01 04` · `hint.sh 01 04 1` |
| 3 | [Kustomize: bases and overlays](../modules/01-cluster-architecture/labs/05-kustomize/task.md) | Cluster Arch | 12 | `run-lab.sh 01 05` → `verify-lab.sh 01 05` · `hint.sh 01 05 1` |

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
