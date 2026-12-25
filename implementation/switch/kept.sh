#!/bin/bash
# a verdict about a module typed whole, in a new session that loads what an earlier session's checks left, against one from nothing, by two processes (probes/kept.jl); and the
# same with an edit between the two sessions: a function of a package, a more specific method of Base's, a membership. logs/kept-<arm>.log
#     (../join/kept.sh on this stage's trees)   [ENGINE=off] tools-local/onnode.sh -c 12 -m 100G -t 3:00:00 -- bash <this>
# The store of checks is emptied; session 1 asks and leaves its image. Each later session has the image in a depot of its own, over the common one, and must load it.
export STORE=1 DSET=kept; source "$(dirname "$0")/common.sh"; D=${JULIA_DEPOT_PATH%%:*}; C=compiled/v1.13/checks; T=$TMPDIR/kept-$ARM; rm -rf $T $D/$C; mkdir -p $T; cd $WORK
edit() { case $1 in none) ;; package) echo 'Base.eval(TraitTables.TableCore, :(numsummary(c::Column, name::String, n::Int, nmiss::Int, T::String)::ColSummary = Base.inferencebarrier(othersummary(c, name, n, nmiss, T))))' ;;
  base) echo 'Base.string(s::String, n::Int) = string(Base.inferencebarrier(1) + 1)' ;;
  membership) echo '@implement mod(:TraitArrayTools).Interpolable Rational{Int}' ;; esac; }
ask() { EDIT="$(edit $2)" SIDE=$1 ANSWERS=$T/$1-$2 $J --project=$WORK $I/join/probes/kept.jl > $T/$1-$2.out 2>&1; echo "$1 $2: exit $? $(grep "^SIDE\|^ERROR" $T/$1-$2.out | cut -c1-300)"; }
{ header; $J --project=$WORK -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' 2>&1 | tail -2 | cut -c1-200
  SIDE=keep ANSWERS=$T/first $J --project=$WORK $I/join/probes/kept.jl 2>&1 | grep "^SIDE\|^ERROR" | sed 's/^/first: /'; for k in $(seq 2400); do ls $D/$C/writer.p* > /dev/null 2>&1 || break; sleep 0.5; done; tail -2 $D/$C/writer.log; ls -l $D/$C | grep "so$" | awk '{print $5, $9}'
  for e in none package base membership; do ( X=$T/depot-$e; mkdir -p $X/$C; cp -a $D/$C/. $X/$C/; export JULIA_DEPOT_PATH=$X:$JULIA_DEPOT_PATH; ask keep $e ) & ask never $e & done; wait
  for e in none package base membership; do echo "== $e: the later session against nothing kept"; grep -q "^SIDE keep.*loaded: none\|^ERROR" $T/keep-$e.out && echo "VOID: the session loaded no image"; python3 -I $I/kept/sides.py $T/keep-$e $T/never-$e | cut -c1-600; done
  for e in package base membership; do echo "== does the edit \"$e\" change an answer? (from nothing, against no edit)"; python3 -I $I/kept/sides.py $T/never-$e $T/never-none | head -1; done
  for k in bounds closed at; do echo "$k questions $(tr '\036' '\n' < $T/never-none | grep -ac "^$k ")"; done; } > $AH/logs/kept-$ARM.log 2>&1
