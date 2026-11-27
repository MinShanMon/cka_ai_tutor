# Lab 01-10 · Node maintenance: cordon, drain, uncordon (10 min)

**Goal:** empty a node safely before maintenance, and know what each drain flag is for.
**Docs:** https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/ · https://kubernetes.io/docs/reference/kubectl/generated/kubectl_drain/

## Task
The worker named in `~/.cka-tutor/session/c10-node` (setup printed it too) needs a kernel patch.

1. Drain it. Every pod except DaemonSet pods must leave the node. The bare pod `c10/standalone` may be deleted. Data in `emptyDir` volumes may be lost.
2. Respect the PodDisruptionBudget `c10/web-pdb`. Don't delete or edit it.
3. "Patch" the node: nothing to do. Then make it schedulable again.
4. At the end, Deployment `c10/web` must have 4/4 and Deployment `c10/cache` 1/1 ready pods.

Note: Deployment `cache` uses a nodeSelector for this node, so it can only come back after you uncordon.
