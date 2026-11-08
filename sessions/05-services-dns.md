# Services & DNS

**Pack 05 · 42 min of labs + ~4 min overhead = 46 min** (fits one 60-min sandbox)

How traffic finds pods: every Service type, EndpointSlices, CoreDNS.

## Start
```bash
git clone https://github.com/MinShanMon/cka_ai_tutor.git cka-tutor && cd cka-tutor && ./bootstrap.sh
run-session.sh 05            # sets up lab 1 and prints its task
```

## Labs

| # | Lab | Domain | Min | Commands |
|---|---|---|---|---|
| 1 | [Pod connectivity and Service types](../modules/03-services-networking/labs/01-service-types/task.md) | Networking | 15 | `run-lab.sh 03 01` → `verify-lab.sh 03 01` · `hint.sh 03 01 1` |
| 2 | [Headless Services and EndpointSlices](../modules/03-services-networking/labs/02-headless-endpointslices/task.md) | Networking | 12 | `run-lab.sh 03 02` → `verify-lab.sh 03 02` · `hint.sh 03 02 1` |
| 3 | [CoreDNS configuration](../modules/03-services-networking/labs/03-coredns/task.md) | Networking | 15 | `run-lab.sh 03 03` → `verify-lab.sh 03 03` · `hint.sh 03 03 1` |

## Flow
1. `run-session.sh next` moves to the next lab. `run-session.sh status` shows where you are.
2. Use hints in order: 1 says where to look, 2 what's wrong, 3 is nearly the answer. Open `solution.md` only after verify passes, or after you've given up.
3. Time boxes: if a lab runs **5 minutes over** its budget, read hint 3, finish it, and move on. You get points for finishing tasks.

## Before minute 55
```bash
end-session.sh      # sandbox: copy the summary into tutor/progress.md on your Mac
```
