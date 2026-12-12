#!/bin/bash
# FT-S1: seed a julia worktree with the build products of a built tree at the same commit, so its build is incremental
# (the playbook §9): every ignored file of the source tree copied, then each absolute symbolic link into the source
# tree repointed at the new tree.   bash seed.sh <built tree> <new tree>
set -eu; ulimit -c 0
S=$(cd "$1" && pwd); D=$(cd "$2" && pwd)
cd "$S"
git ls-files --others --ignored --exclude-standard --directory | grep -v '^tw-build.log$' > /tmp/seed-$$.lst
rsync -a -r --files-from=/tmp/seed-$$.lst "$S/" "$D/"
rm -f /tmp/seed-$$.lst
n=0
while IFS= read -r l; do
  t=$(readlink "$l")
  case $t in "$S"*) ln -sfn "$D${t#$S}" "$l"; n=$((n+1)) ;; esac
done < <(find "$D/usr" "$D/usr-staging" "$D/stdlib" "$D/deps" -type l 2>/dev/null)
echo "repointed $n links"
grep -rl "$S" "$D/usr/share/julia" --include='*.toml' 2>/dev/null | head -3 || true
find "$D/usr/share/julia" -maxdepth 2 -type l -exec ls -l {} \; | head -5
