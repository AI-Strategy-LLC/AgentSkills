#!/usr/bin/env bash
# Sandboxed install/uninstall checks for both installers. Writes only to temp dirs.
set -euo pipefail
cd "$(cd "$(dirname "$0")/.." && pwd)"
fail() { echo "FAIL: $1" >&2; exit 1; }
count() { ls "$1" 2>/dev/null | wc -l | tr -d ' '; }

for installer in install.sh ato/install.sh; do
    t=$(mktemp -d)
    run() { bash "$installer" --from . --dest "$t" -y "$@" >/dev/null; }
    run --for opencode
    skills=$(count "$t/.agents/skills")
    run --for goose
    run --for goose --uninstall
    [ "$(count "$t/.agents/skills")" = "$skills" ] \
        || fail "$installer: uninstalling goose removed skills opencode still uses"
    [ "$(count "$t/goose/agents")" = 0 ] || fail "$installer: goose agents left behind"
    run --for opencode --uninstall
    [ "$(count "$t/.agents/skills")" = 0 ] || fail "$installer: last uninstall left skills"
    [ "$(count "$t/opencode/agents")" = 0 ] || fail "$installer: opencode agents left behind"
    rm -rf "$t"
done
echo "all installer tests pass"
