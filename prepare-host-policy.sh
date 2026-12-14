#!/bin/sh
# One-time host preparation for existing installations; leaves running services alone.
set -eu
image=${1:?Usage: prepare-host-policy.sh SUPERVISOR_IMAGE}
test "$(id -u)" = 0 || { echo 'Run as root on the Docker daemon host.' >&2; exit 1; }
script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
install -m 0755 "$script_dir/templates/agenticsec-prepare-operator-apparmor.sh" \
    /usr/local/bin/agenticsec-prepare-operator-apparmor.sh
install -m 0755 "$script_dir/templates/agenticsec-supervisor-check-upgrade.sh" \
    /usr/local/bin/agenticsec-supervisor-check-upgrade.sh
/usr/local/bin/agenticsec-prepare-operator-apparmor.sh "$image"
echo 'Host policy and future upgrade preparation installed. No services restarted.'
