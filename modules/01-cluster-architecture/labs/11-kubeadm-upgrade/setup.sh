#!/usr/bin/env bash
# DESTRUCTIVE (irreversible without a snapshot): picks the upgrade target for this cluster.
#   next minor if pkgs.k8s.io has it, else a newer patch of the current minor, else nothing.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
CP=$(control_plane_node); W=$(first_worker)
[ -n "$CP" ] || die "no control plane node"
cur=$(nexec "$CP" 'kubeadm version -o short' | tail -1 | sed 's/^v//')
maj_min="${cur%.*}"; minor="${maj_min#*.}"; next="1.$((minor+1))"
target=""
if t=$(curl -fsSL "https://dl.k8s.io/release/stable-$next.txt" 2>/dev/null) && \
   curl -fsSL -o /dev/null "https://pkgs.k8s.io/core:/stable:/v$next/deb/Release" 2>/dev/null; then
  target="${t#v}"
elif t=$(curl -fsSL "https://dl.k8s.io/release/stable-$maj_min.txt" 2>/dev/null) && [ "${t#v}" != "$cur" ]; then
  target="${t#v}"
fi
for n in $(kubectl get nodes -o name); do kubectl uncordon "${n#node/}" >/dev/null 2>&1 || true; done
printf '%s\n%s\n%s\n%s\n' "${target:-none}" "$cur" "$CP" "${W:-}" > "$CKA_SESSION/c11"
if [ -z "$target" ]; then
  warn "no newer Kubernetes release available for v$cur. Practise 'kubeadm upgrade plan' only (verify will just check health)."
  is_local && echo "      Locally: set K8S_VERSION=$K8S_UPGRADE_FROM_MINOR in local-lab/config.env and rebuild, to practise $K8S_UPGRADE_FROM_MINOR -> $K8S_EXAM_MINOR."
  exit 0
fi
is_local && warn "LOCAL: make sure you have a clean snapshot (local-lab/snapshot.sh) - an upgrade cannot be undone."
info "current: v$cur  ->  target: v$target   (control plane: $CP, worker: ${W:-none})"
