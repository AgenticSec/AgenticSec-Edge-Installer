#!/bin/sh
# Export the version-matched host policy installer from the Supervisor image.
set -eu
image=${1:?Usage: agenticsec-prepare-operator-apparmor.sh SUPERVISOR_IMAGE}
security_options=$(docker info --format '{{json .SecurityOptions}}')
case "$security_options" in
  *'"name=apparmor"'*) ;;
  *) exit 0 ;;
esac
profile=$(docker image inspect --format '{{index .Config.Labels "com.agenticsec.operator-apparmor"}}' "$image")
case "$profile" in
  ''|'<no value>') echo 'Legacy Supervisor image: no additional AppArmor policy declared.'; exit 0 ;;
esac
helper=$(mktemp)
trap 'rm -f "$helper"' EXIT HUP INT TERM
docker run --rm --network none --read-only --cap-drop ALL --security-opt no-new-privileges \
  --entrypoint /bin/cat "$image" /opt/agenticsec/bin/install-operator-apparmor.sh > "$helper"
sh "$helper" "$image"
