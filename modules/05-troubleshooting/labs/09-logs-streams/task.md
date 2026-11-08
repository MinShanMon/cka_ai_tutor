# Lab 05-09 · Container output streams: logs, crictl, journalctl (12 min)

**Goal:** get logs out by every route the exam uses: `kubectl logs`, `crictl` on the node, and `journalctl` for the kubelet.
**Docs:** https://kubernetes.io/docs/concepts/cluster-administration/logging/ · https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/

## Task (namespace `t09`)
Pods `multi` and `crasher` run on the same node. `kubectl -n t09 get pod -o wide` shows which.

On your **kubectl machine**:
1. Save the logs of the **previous**, crashed instance of `crasher` to `~/cka-answers/t09-previous.log`.
2. From pod `multi`, save only the lines containing `ERROR` from the **`sidecar`** container's logs to `~/cka-answers/t09-errors.log`.

On the **node** (`ssh <node>`, `sudo -i`). Write these files as root under `/root/cka-answers/`:

3. Use `crictl` to find the container ID of the `app` container of pod `multi`. Write it (short or full ID) to `/root/cka-answers/t09-container-id.txt`.
4. Use `journalctl` to find one kubelet log line about the back-off restarting of container `crasher`. Write that line to `/root/cka-answers/t09-kubelet.log`.
