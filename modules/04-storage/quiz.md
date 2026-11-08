# Storage quiz

1. A PVC stays Pending with "waiting for first consumer to be created before binding". Is that an error?
   <details><summary>Answer</summary>No. The StorageClass uses `WaitForFirstConsumer`, so the PVC binds once a pod uses it.</details>
2. Which four things must match for a PVC to bind to a static PV?
   <details><summary>Answer</summary>storageClassName, access modes (a subset), capacity (≥ the request), and the selector or volumeName if one is set.</details>
3. What phase does a PV with `Retain` enter after its PVC is deleted? How do you reuse it?
   <details><summary>Answer</summary>`Released`. Clean up the data, then remove `spec.claimRef` (`kubectl patch pv X -p '{"spec":{"claimRef":null}}'`) so it becomes `Available`.</details>
4. What's the default reclaim policy of dynamically provisioned PVs?
   <details><summary>Answer</summary>Whatever the StorageClass's `reclaimPolicy` says. It defaults to `Delete`.</details>
5. How do you mark a StorageClass as the default?
   <details><summary>Answer</summary>With the annotation `storageclass.kubernetes.io/is-default-class: "true"`. Set it to false on the old default.</details>
6. RWO vs RWOP?
   <details><summary>Answer</summary>RWO limits the volume to one **node**. RWOP limits it to one **pod**.</details>
7. Can you shrink a PVC?
   <details><summary>Answer</summary>No, you can only expand it, and only when the StorageClass has `allowVolumeExpansion: true` and the driver supports it.</details>
8. What does `storageClassName: ""` on a PVC mean?
   <details><summary>Answer</summary>No class: bind only to PVs without a class, and never use the default class or dynamic provisioning.</details>
9. emptyDir vs hostPath?
   <details><summary>Answer</summary>emptyDir lives as long as the pod and is shared between its containers. `medium: Memory` puts it in tmpfs. hostPath is a directory on the node that outlives the pod. It's node-specific and a security risk.</details>
10. What can a projected volume combine?
    <details><summary>Answer</summary>ConfigMaps, Secrets, downwardAPI items and ServiceAccount tokens, all in one directory.</details>
11. A pod using an RWO PVC can't start on node B because the volume is attached to node A. What are your options?
    <details><summary>Answer</summary>Schedule it on node A (affinity), or delete the old pod first. It's normal behaviour for RWO.</details>
