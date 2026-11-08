# CKA Exam Facts (verified)

**Date checked:** 2026-11-08
**Re-check before booking.** The exam moves to each new Kubernetes minor version about 4–8 weeks after its release. The next minor, v1.38, is expected around December 2026, so the exam may switch to it in early 2027.

## Summary

| Item | Value | Source |
|---|---|---|
| Kubernetes version | **v1.37** (the brief assumed v1.35) | LF exam page, LF FAQ, CNCF curriculum `CKA_Curriculum_v1.37.pdf` |
| Duration | 2 hours | LF exam page, LF FAQ |
| Tasks | 15–20 performance-based tasks, all on the command line | LF Exam Tips |
| Passing score | **66%** | LF FAQ: "a score of 66% or above must be earned to pass" |
| Results | Emailed within 24 hours | LF FAQ |
| Retake | 1 free retake included | LF exam page |
| Price | US$445 (exam only) | LF exam page |
| Validity | 2 years; 12-month eligibility window from purchase | LF exam page |
| Simulator | Killer.sh: 2 sessions, 36 h each, 17 questions | LF exam page |

## Domains and competencies (CNCF curriculum v1.37)

| Weight | Domain | Competencies (verbatim from the PDF) |
|---|---|---|
| **30%** | Troubleshooting | Troubleshoot clusters and nodes · Troubleshoot cluster components · Monitor cluster and application resource usage · Manage and evaluate container output streams · Troubleshoot services and networking |
| **25%** | Cluster Architecture, Installation & Configuration | Manage role based access control (RBAC) · Prepare underlying infrastructure for installing a Kubernetes cluster · Create and manage Kubernetes clusters using kubeadm · Manage the lifecycle of Kubernetes clusters · Implement and configure a highly-available control plane · Use Helm and Kustomize to install cluster components · Understand extension interfaces (CNI, CSI, CRI, etc.) · Understand CRDs, install and configure operators |
| **20%** | Services & Networking | Understand connectivity between Pods · Define and enforce Network Policies · Use ClusterIP, NodePort, LoadBalancer service types and endpoints · Use the Gateway API to manage Ingress traffic · Know how to use Ingress controllers and Ingress resources · Understand and use CoreDNS |
| **15%** | Workloads & Scheduling | Understand application deployments and how to perform rolling update and rollbacks · Use ConfigMaps and Secrets to configure applications · Configure workload autoscaling · Understand the primitives used to create robust, self-healing, application deployments · Configure Pod admission and scheduling (limits, node affinity, etc.) |
| **10%** | Storage | Implement storage classes and dynamic volume provisioning · Configure volume types, access modes and reclaim policies · Manage persistent volumes and persistent volume claims |

The weights match the brief's assumptions exactly.

## Allowed documentation during the exam

Use only the browser inside the exam VM, and only for your own work on the tasks:

- https://kubernetes.io/docs/ and https://kubernetes.io/blog/ (translated versions are allowed; English is the most current)
- https://helm.sh/docs/
- https://gateway-api.sigs.k8s.io/ (**CKA only**)
- Task-specific links in each question's Quick Reference box
- Content installed by the Linux distribution (`/usr/share/...`, man pages)

You may use the kubernetes.io search box, but you **must not open external search results**.

## Exam environment

```mermaid
flowchart LR
  base["base host<br/>(no kubectl)"] -- "ssh &lt;node&gt;" --> n1["task host<br/>kubectl + k alias + completion<br/>yq, curl, wget, man"]
  n1 -- "exit" --> base
  n1 -- "sudo -i" --> root["root on host"]
```

- Every task names a host. Connect with `ssh <nodename>`. **Nested SSH is not supported**, so `exit` back to `base` before moving to the next host.
- `kubectl` with the `k` alias and bash completion is already set up on the task hosts. `base` has none of these tools.
- Get root with `sudo -i` or prefix single commands with `sudo`.
- Terminal copy/paste is **Ctrl+Shift+C / Ctrl+Shift+V**. Ctrl+W closes the Chrome tab; use Ctrl+Alt+W instead.
- The Insert key is disabled. In vim, press `i` to insert.
- Never reboot the base node.
- Use one monitor only. No other apps may run during the exam.

## Ecosystem changes that affect the labs

| Change | Effect on this repo |
|---|---|
| **Ingress-NGINX retired March 2026.** Kubernetes SIG Network and the SRC announced it in Nov 2025 and repeated it on 2026-01-29. It gets no more releases or security fixes. | Ingress labs use **Traefik** (multi-arch), which serves as both an Ingress controller and a Gateway API controller. The Ingress *resource* is still GA and still on the curriculum. |
| Gateway API is on the CKA curriculum, and gateway-api.sigs.k8s.io is an allowed doc site | Two Gateway API labs plus mock tasks |
| PodSecurityPolicy (removed v1.25) and dockershim (removed v1.24) | Not used anywhere. The runtime is containerd via CRI |
| v1.37 released 2026-08-26; v1.36 is the previous minor | `local-lab/config.env` installs v1.36 for upgrade practice and v1.37 by default |

## Sources

- Linux Foundation CKA exam page: https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/
- LF FAQ (pass mark, version): https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks
- LF Exam Tips (environment, task count): https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad
- LF Resources Allowed: https://docs.linuxfoundation.org/tc-docs/certification/certification-resources-allowed
- CNCF curriculum repo: https://github.com/cncf/curriculum (file `CKA_Curriculum_v1.37.pdf`)
- Ingress-NGINX retirement: https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/ and https://kubernetes.io/blog/2026/01/29/ingress-nginx-statement/
- Kubernetes release info: https://www.kubernetes.dev/resources/release/

> Note: the LF exam page still links a curriculum PDF labelled v1.35, but its text, the FAQ, and the CNCF repo all say v1.37. This repo follows **v1.37**.
