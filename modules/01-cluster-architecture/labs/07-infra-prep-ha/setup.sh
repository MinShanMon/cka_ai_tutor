#!/usr/bin/env bash
# Removes the *persistent* kubeadm prerequisites on a worker (runtime values stay, so nothing breaks now,
# but the node would fail after a reboot). Originals go to /root/cka-tutor-backup/c07/.
set -euo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
W=$(first_worker); [ -n "$W" ] || W=$(control_plane_node)
echo "$W" > "$CKA_SESSION/c07-node"
CP=$(control_plane_node)
"$CKA_ROOT/scripts/components/node-tools.sh" "$CP" >/dev/null
rm -f "${CKA_ANS:?}"/c07-*
nexec "$W" - <<SH
set -e
B=$BACKUP_DIR/c07; mkdir -p \$B
for f in \$(grep -lE 'br_netfilter|overlay' /etc/modules-load.d/*.conf 2>/dev/null) \$(grep -lE 'ip_forward|bridge-nf-call' /etc/sysctl.d/*.conf 2>/dev/null); do
  case "\$f" in */99-sysctl.conf) continue;; esac
  mv "\$f" \$B/ 2>/dev/null || true
done
# a commented-out but *active-looking* swap line, to check you read fstab carefully
grep -q 'cka-tutor swap' /etc/fstab || echo '# /swap.img none swap sw 0 0   # cka-tutor swap (disabled)' >> /etc/fstab
SH
info "prerequisite config files removed on $W (runtime still OK)"
