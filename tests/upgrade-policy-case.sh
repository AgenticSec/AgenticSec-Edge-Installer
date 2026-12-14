#!/bin/sh
# Container-only test: the image must not advance when host preparation fails.
set -eu
mkdir -p /etc/agenticsec/supervisor
printf '%s\n' '{"image_tag":"fixture-old","target_image_tag":"fixture-new"}' > /etc/agenticsec/supervisor/state.json
cat > /usr/local/bin/agenticsec-prepare-operator-apparmor.sh <<'HELPER'
#!/bin/sh
printf '%s\n' "$1" > /tmp/policy-image
exit "$POLICY_EXIT"
HELPER
chmod 0755 /usr/local/bin/agenticsec-prepare-operator-apparmor.sh
sh /src/templates/agenticsec-supervisor-check-upgrade.sh
test "$(cat /tmp/policy-image)" = ghcr.io/agenticsec/agenticsec-supervisor:fixture-new
if test "$POLICY_EXIT" = 0; then expected=fixture-new; else expected=fixture-old; fi
test "$(jq -r .image_tag /etc/agenticsec/supervisor/state.json)" = "$expected"
test "$(jq -r .target_image_tag /etc/agenticsec/supervisor/state.json)" = null
echo "Upgrade host preparation POLICY_EXIT=$POLICY_EXIT: OK"
