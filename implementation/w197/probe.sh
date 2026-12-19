#!/bin/bash
# w197 (W-197, E-634): prog/hookstate.jl in each way a process loads the library, on one julia tree and one tree of the
# library; the lines `hookstate: …` of each, in logs/probe-<label>.log.
#   session      a session (no output)
#   image        a trimmed build's process (juliac-buildscript.jl, --trim=safe, as build.sh and ../w166/build_c.sh), the
#                library from its image (written first into this run's depot), ended after the program's load
#   source       the same with --compiled-modules=no: the library from its source
#   sysimage     a process that writes a system image (--output-o, --output-incremental=no, no trim; the load path set as
#                juliac-buildscript.jl sets it), ended after the load
#   make_exe     make_executable(main, path; keep = true) from a session: the hookstate lines of its build's log, and
#                the binary's output (a full build)
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this> <label> <julia tree> <library tree> [way ...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia; SYS=$T/usr/lib/julia/sys.so
D0=$R/wt/w197-depot-probe-$label; mkdir -p $D0
export JULIA_DEPOT_PATH=$D0:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/probe-$label.log; P=$H/prog/hookstate.jl
echo "# probe $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J -t 1 -J $SYS --startup-file=no --project=$LIB -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])' > $H/logs/probe-$label-images.log 2>&1
echo "images: exit $?" >> $L
B="--output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl $P --output-exe true"
for w in ${@:-session image source sysimage make_exe}; do
  D=$(mktemp -d -p $R/wt w197-probe-XXXX); s=$(date +%s)
  case $w in
    session)  HOOKSTATE_EXIT=1 timeout -s KILL 300 nice -n 10 $J -t 1 -J $SYS --startup-file=no --project=$LIB $P > $D/out 2>&1 ;;
    image)    HOOKSTATE_EXIT=1 timeout -s KILL 300 nice -n 10 $J -t 1 -J $SYS --startup-file=no --history-file=no --project=$LIB --output-o $D/o.a $B > $D/out 2>&1 ;;
    source)   HOOKSTATE_EXIT=1 timeout -s KILL 300 nice -n 10 $J -t 1 -J $SYS --startup-file=no --history-file=no --project=$LIB --compiled-modules=no --output-o $D/o.a $B > $D/out 2>&1 ;;
    sysimage) HOOKSTATE_EXIT=1 timeout -s KILL 300 nice -n 10 $J -t 1 -J $SYS --startup-file=no --history-file=no --project=$LIB --output-o $D/s.o --output-incremental=no \
                -e 'Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); include(ARGS[1])' $P > $D/out 2>&1 ;;
    make_exe) HOOKSTATE_EXIT=0 TMPDIR=$D timeout -s KILL 900 nice -n 10 $J -t 1 -J $SYS --startup-file=no --project=$LIB -e "
                include(\"$P\"); using TraitWorld
                try
                    make_executable(main, \"$D/bin\"; keep = true); Core.println(Core.stderr, \"make_exe: built\")
                catch err
                    Core.println(Core.stderr, \"make_exe: raised \", typeof(err), \": \", first(replace(sprint(showerror, err), '\n' => ' '), 300))
                end" > $D/session.out 2>&1
              cat $D/jl_*/build.log > $D/out 2>/dev/null; grep '^make_exe:' $D/session.out >> $D/out
              [ -x $D/bin ] && echo "make_exe: binary \"$(timeout 60 $D/bin a b 2>&1 | tr '\n' ' ' | cut -c1-200)\"" >> $D/out ;;
  esac
  rc=$?
  cp $D/out $H/logs/probe-$label-$w.out
  echo "== $w: exit $rc ($(( $(date +%s) - s )) s)" >> $L
  grep -E '^(hookstate|make_exe):' $D/out | sed 's/^/    /' >> $L
  rm -rf $D
done
cat $L
