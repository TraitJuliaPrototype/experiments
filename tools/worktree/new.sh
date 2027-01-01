#!/bin/bash
# A worktree of this repository for one stage, without the logs of the other stages: about 18,000 files for 84,000.
#     bash experiments/tools/worktree/new.sh <folder> <stage> [<revision>] [<reference run> ...]
# Makes the branch <stage> from <revision> (default origin/main), or takes it if it exists. Left out of the folder, not of the
# repository: implementation/*/logs/ and implementation/oracle-runs/. Kept: both of the stage's own, and the reference runs named.
# More of it later, in the worktree:  git sparse-checkout add '/implementation/<other stage>/logs/'
# All of it:                          git sparse-checkout disable
set -eu
[ $# -ge 2 ] || { sed -n '2,7p' "$0"; exit 1; }
D=$(realpath -m "$1"); S=$2; V=${3:-origin/main}; shift $(( $# > 3 ? 3 : $# ))
R=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
if git -C "$R" rev-parse -q --verify "refs/heads/$S" > /dev/null; then git -C "$R" worktree add -q --no-checkout "$D" "$S"
else git -C "$R" worktree add -q --no-checkout --no-track -b "$S" "$D" "$V"; fi
P=('/*' '!/implementation/*/logs/' '!/implementation/oracle-runs/*' "/implementation/$S/logs/" "/implementation/oracle-runs/$S*/" '/implementation/gates/logs/')
for r in "$@"; do P+=("/implementation/oracle-runs/$r/"); done
git -C "$D" sparse-checkout set --no-cone "${P[@]}"
git -C "$D" checkout -q
echo "$D: branch $S at $(git -C "$D" rev-parse --short HEAD), $(git -C "$D" ls-files -t | grep -vc '^S') of $(git -C "$D" ls-files | wc -l) files"
