#!/bin/sh
# Exercise policy preparation without privileges, containers, or host changes.
set -eu
repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
cat > "$work/docker" <<'DOCKER'
#!/bin/sh
printf '%s\n' "$*" >> "$CALLS"
case "$1" in
  info) cat "$FIXTURE_SECURITY_JSON_FILE" ;;
  image) printf '%s\n' "$PROFILE_LABEL" ;;
  run) printf '#!/bin/sh\nprintf "%%s\\n" "$1" > "$HELPER_CALL"\nexit "$HELPER_EXIT"\n' ;;
  *) exit 1 ;;
esac
DOCKER
chmod 0755 "$work/docker"
export PATH="$work:$PATH" CALLS="$work/calls" HELPER_CALL="$work/helper"
export FIXTURE_SECURITY_JSON_FILE="$work/security.json" PROFILE_LABEL=agenticsec-operator-v1 HELPER_EXIT=0
printf '%s\n' '["name=apparmor"]' > "$FIXTURE_SECURITY_JSON_FILE"
sh "$repo/templates/agenticsec-prepare-operator-apparmor.sh" supervisor:fixture
test "$(cat "$HELPER_CALL")" = supervisor:fixture
grep -q -- '--network none --read-only --cap-drop ALL --security-opt no-new-privileges' "$CALLS"
export HELPER_EXIT=1
if sh "$repo/templates/agenticsec-prepare-operator-apparmor.sh" supervisor:fixture; then
  echo 'Policy installer failure was hidden' >&2; exit 1
fi
rm -f "$HELPER_CALL"
export PROFILE_LABEL=''
sh "$repo/templates/agenticsec-prepare-operator-apparmor.sh" supervisor:legacy
test ! -f "$HELPER_CALL"
printf '%s\n' '["name=seccomp"]' > "$FIXTURE_SECURITY_JSON_FILE"
export PROFILE_LABEL=agenticsec-operator-v1
sh "$repo/templates/agenticsec-prepare-operator-apparmor.sh" supervisor:fixture
test ! -f "$HELPER_CALL"
echo 'Policy preparation success, failure, legacy, and inactive cases: OK'
