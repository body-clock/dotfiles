#!/bin/bash
# Match Firefox's per-process profile lock to its display name. Leave unknown
# profiles in place, and always target the detected window even if focus changes.
set -eu

window=${AEROSPACE_WINDOW_ID:?Expected an AeroSpace window callback}
pid=$(aerospace echo --window-id "$window" -- '%{app-pid}')
firefox="$HOME/Library/Application Support/Firefox"
lock=$(lsof -a -p "$pid" -Fn "$firefox"/Profiles/*/.parentlock | sed -n 's/^n//p')
[[ -n "$lock" ]] || exit 0

for db in "$firefox"/"Profile Groups"/*.sqlite; do
    [[ -f "$db" ]] || continue
    while IFS='|' read -r path name; do
        [[ "$lock" == "$firefox/$path/.parentlock" ]] || continue
        case "$name" in
            Work)     workspace=F ;;
            Personal) workspace=A ;;
            *)        continue ;;
        esac
        aerospace move-node-to-workspace --window-id "$window" "$workspace"
        exit 0
    done < <(sqlite3 -readonly "$db" 'SELECT path, name FROM Profiles')
done
