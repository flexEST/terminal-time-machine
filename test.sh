#!/usr/bin/env bash
set -eu
cli=$(realpath "$(dirname "$0")/ttm")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export TTM_HOME="$tmp/state"
mkdir "$tmp/work"
cd "$tmp/work"
printf '%s\n' 'mkdir sub' 'cd sub' 'echo good > config' 'echo broken > config && false' 'exit 0' | "$cli" session
[[ $("$cli" timeline | wc -l) -eq 4 ]]
row=$("$cli" timeline broken)
[[ $(cut -f1,4 <<< "$row") == $'4\t1' ]]
"$cli" rollback 4 "$tmp/restored"
[[ $(cat "$tmp/restored/sub/config") == good ]]
[[ $(cat sub/config) == broken ]]
if "$cli" rollback 4 "$tmp/restored"; then exit 1; fi
printf 'replay\n' | "$cli" replay 3 "$tmp/replayed"
[[ $(cat "$tmp/replayed/sub/config") == good ]]
