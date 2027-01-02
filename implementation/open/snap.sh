#!/bin/bash
# snap.sh: the library at the stage's last commit in a root of its own in scratch, so that a long run reads one source while the tree is edited.  SNAP=/p/tmp/$USER/tw/openfix/snap
#   snap.sh remove
W=/p/projects/coen/julia-trait-bound/wt; N=/p/tmp/$USER/tw/openfix/snap; T=$W/noread-tw
[ "$1" = remove ] && { git -C $T worktree remove $N/TraitWorld; rm -r $N; exit; }
if [ -d $N/TraitWorld ]; then git -C $N/TraitWorld checkout -q --detach $(git -C $T rev-parse HEAD)
else mkdir -p $N; git -C $T worktree add -q --detach $N/TraitWorld HEAD; for x in $W/noread-root/* $W/noread-root/.[a-z]*; do n=$(basename $x); [ -e $N/$n ] || ln -s $x $N/$n; done; rm $N/work; cp -r $W/noread-root/work $N/work; fi
git -C $N/TraitWorld log --oneline -1
