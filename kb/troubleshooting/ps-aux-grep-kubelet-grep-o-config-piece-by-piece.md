---
question: "What does ps aux | grep kubelet | grep -o -- '--config=[^ ]*' do, piece by piece?"
domain: troubleshooting
tags: ps aux, grep, grep -o, regex, kubelet flags, --config, process command line, pipe
k8s: "1.37"
source: model + run on cka-w1 (v1.37.2)
refs: https://kubernetes.io/docs/reference/command-line-tools-reference/kubelet/, man ps, man grep
created: 2026-12-01
updated: 2026-12-01
last_asked: 2026-12-01
times_asked: 2
---

# What does ps aux | grep kubelet | grep -o -- '--config=[^ ]*' do, piece by piece?

## Answer
It prints **which config file the running kubelet was started with**, by reading the kubelet's command line from the process list. Three commands joined by pipes (`|` = "send my output into the next command"):

| Piece | What it does | Output on cka-w1 |
|---|---|---|
| `ps aux` | list every running process with its full command line (`a` = all users, `u` = user column, `x` = also processes with no terminal, like services) | ~150 lines |
| `grep kubelet` | keep only lines containing `kubelet` | the kubelet line, plus the `grep kubelet` line itself |
| `grep -o -- '--config=[^ ]*'` | `-o` prints **only the matching part**, not the whole line | `--config=/var/lib/kubelet/config.yaml` |

The pattern `--config=[^ ]*`:
```
--config=      the literal text
[^ ]           one character that is NOT a space   ([...] = one char from a set, ^ inside = "not")
*              repeat the previous thing 0+ times
=> "--config=" followed by everything up to the next space (= the file path)
```
The `--` before the pattern means "end of grep's own options". Without it grep reads `--config=...` as an option of grep and fails with `unrecognized option`.

The full kubelet line it cuts from:
```
root  983 ... /usr/bin/kubelet --bootstrap-kubeconfig=/etc/kubernetes/bootstrap-kubelet.conf
              --kubeconfig=/etc/kubernetes/kubelet.conf --config=/var/lib/kubelet/config.yaml
```

## How to find it in the exam
1. `ps aux | grep kubelet` alone first: read the whole line, see every flag the kubelet runs with.
2. Add `| grep -o -- '--config=[^ ]*'` (or `'--<any-flag>=[^ ]*'`) to cut out one flag.
3. Alternative that shows how it's started: `systemctl cat kubelet` (unit file + kubeadm drop-in that sets `KUBELET_CONFIG_ARGS=--config=...`).
4. The same trick works for control-plane flags: `ps aux | grep kube-apiserver | grep -o -- '--etcd-servers=[^ ]*'`.

## Example
```bash
ssh cka-w1
ps aux | grep kubelet | grep -o -- '--config=[^ ]*'      # --config=/var/lib/kubelet/config.yaml
sudo grep -i staticpod /var/lib/kubelet/config.yaml       # staticPodPath: /etc/kubernetes/manifests
```

## Check
On cka-w1 it prints two lines:
```
--config=/var/lib/kubelet/config.yaml
--config=[^
```
The second line is noise: the `grep -o` process itself is in the `ps` list, and its own command line contains `--config=[^`. Ignore it, or filter it out with `ps aux | grep [k]ubelet` (the pattern `[k]ubelet` matches "kubelet" but not the text "[k]ubelet").

## Exam traps
- Forgetting `--` before a pattern that starts with `-` → grep error.
- Running it on the wrong machine: it shows the kubelet of the node you're on.
- `ps aux | grep kubelet` on the control plane also matches `kube-apiserver --kubelet-...` flags. Look for the line starting with `/usr/bin/kubelet`.

## Related
- kb/workloads-scheduling/that-node-mean-static-pod-task-find-kubelet-s-staticpodpath.md (what to do with the config path)
- Lab 02-06 Static pods, Q1. Troubleshooting labs (kubelet won't start: check its flags and config file).

## Also asked as
- What does ps aux | grep kubelet | grep -o -- '--config=[^ ]*' do, piece by piece? (2026-12-01)
- explain this cli. ps aux | grep kubelet | grep -o -- '--config=[^ ]*' (2026-12-01)
