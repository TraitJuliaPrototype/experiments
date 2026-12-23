#!/bin/bash
# m391: a julia worktree seeded from a built tree (playbook, §9): every file git ignores copied, the links repointed.
#     seed.sh <built tree> <new worktree>
set -eu; H=$(cd "$(dirname "$0")" && pwd)
S=$(cd "$1" && pwd -P); T=$(cd "$2" && pwd -P)
cd "$S"; git ls-files -o -i --exclude-standard --directory | while IFS= read -r f; do f=${f%/}; mkdir -p "$T/$(dirname "$f")"; [ -e "$T/$f" ] || cp -a "$f" "$T/$f"; done
find "$T" -path "$T/.git" -prune -o -type l -lname "$S/*" -print | while IFS= read -r l; do t=$(readlink "$l"); ln -sfn "$T${t#$S}" "$l"; done
echo "links to the source left: $(find "$T" -type l -lname "$S/*" | wc -l)"
bash "$H/../../tools/seedcheck/seedcheck.sh" --fix "$T"
