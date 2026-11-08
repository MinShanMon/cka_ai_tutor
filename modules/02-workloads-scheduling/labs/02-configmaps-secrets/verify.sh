#!/usr/bin/env bash
set -uo pipefail
source "$(cd "$(dirname "$0")/../../../.." && pwd)/scripts/lib.sh"
x() { kubectl -n w02 exec app -- sh -c "$1" 2>/dev/null; }
check_eq "app-config APP_MODE/APP_PORT" "$(kj -n w02 cm app-config '{.data.APP_MODE}/{.data.APP_PORT}')" "prod/8080"
check "app-config has key settings.ini with file content" sh -c "kubectl -n w02 get cm app-config -o jsonpath='{.data.settings\.ini}' | grep -q 'threads=8'"
check_eq "secret db-creds username" "$(kj -n w02 secret db-creds '{.data.username}' | base64 --decode 2>/dev/null)" "admin"
check_eq "secret db-creds password" "$(kj -n w02 secret db-creds '{.data.password}' | base64 --decode 2>/dev/null)" 'S3cr3t!'
check_retry "pod app Ready" 60 sh -c "[ \"\$(kubectl -n w02 get pod app -o jsonpath='{.status.conditions[?(@.type==\"Ready\")].status}')\" = True ]"
check_eq "env MODE=prod" "$(x 'echo $MODE')" "prod"
check_eq "env username/password from secret" "$(x 'echo $username/$password')" 'admin/S3cr3t!'
check "/etc/app/settings.ini mounted" sh -c "kubectl -n w02 exec app -- cat /etc/app/settings.ini | grep -q threads=8"
check "/etc/creds has username + password files" sh -c "kubectl -n w02 exec app -- ls /etc/creds | grep -q password"
check "/etc/creds mounted read-only" sh -c "kubectl -n w02 get pod app -o jsonpath='{range .spec.containers[0].volumeMounts[*]}{.mountPath}={.readOnly}{\"\\n\"}{end}' | grep -qx '/etc/creds=true'"
check_eq "configmap release immutable, version 1.0" "$(kj -n w02 cm release '{.immutable}/{.data.version}')" "true/1.0"
verify_done
