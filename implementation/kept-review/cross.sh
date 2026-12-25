#!/bin/bash
# cross.sh: every edit of user.jl between two checks, before the first check of a session that loads another's image, and the reverse: an image written under the edit
source "$(dirname "$0")/env.sh"; head_of; W=$R/wt/krv-work/cross-$$; mkdir -p $W/p; cp -r $PH/pkgs/* $W/p/; export JULIA_LOAD_PATH=@:$W/p:@stdlib; export OLD=$JULIA_DEPOT_PATH PH W ARM
go() { d=$1; shift; source $PH/env.sh; JULIA_DEPOT_PATH=$d:$OLD jl $PH/user.jl "$@" 2>&1 | cut -c1-900 | head -${H:-14}; }; export -f go
waits() { for k in $(seq 240); do ls $1/compiled/v1.13/checks/*.so > /dev/null 2>&1 && ! ls $1/compiled/v1.13/checks/writer.p* > /dev/null 2>&1 && return; sleep 0.5; done; echo "no image in $1"; tail -3 $1/compiled/v1.13/checks/writer.log; }; export -f waits
mkdir -p $W/d0; go $W/d0 write nothing; go $W/d0 write "D before" > /dev/null; go $W/d0 write "C before A" > /dev/null; mkdir -p $W/d1; cp -r $W/d0/. $W/d1; rm -rf $W/d1/compiled/v1.13/checks; go $W/d1 write nothing; waits $W/d1
ls $W/d1/compiled/v1.13/checks | head
grep -o '^    "[^"]*" => (' $PH/user.jl | cut -d'"' -f2 > $W/edits; echo "package D" >> $W/edits; echo "B before A" >> $W/edits; echo "D before" >> $W/edits
echo '--- within'; xargs -a $W/edits -d '\n' -P ${N:-12} -I{} bash -c 'go $W/d0 within "{}"'
echo '--- across'; xargs -a $W/edits -d '\n' -P ${N:-12} -I{} bash -c 'e="{}"; d=$W/a-$(echo "$e" | md5sum | cut -c1-8); mkdir -p $d; cp -r $W/d1/. $d/; go $d across "$e"; rm -rf $d'
echo '--- written under the edit'; xargs -a $W/edits -d '\n' -P ${N:-12} -I{} bash -c 'e="{}"; d=$W/b-$(echo "$e" | md5sum | cut -c1-8); mkdir -p $d; cp -r $W/d0/. $d/; rm -rf $d/compiled/v1.13/checks; go $d writeedited "$e" > /dev/null; waits $d; echo "written under [$e]: $(go $d across nothing)"; rm -rf $d'
rm -rf $W
