#!/bin/bash
# s475 (E-888), from m368's cover.sh: the table: every row of prog/rows.jl, in a session and with the row's methods in a package's image, each a
# process of its own, on one julia tree.
#     tools-local/onnode.sh -c 16 -m 60G -t 0:40:00 -- bash <this> <label> <julia tree> [library tree]
# Log: logs/cover-<label>.log. ONLY=<regex> takes some rows; GUARDS=1 prints the entries of one function with their guards.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
[ "$(hostname -s)" = csp14c08 ] && { echo "csp14c08 is not to be used: run again"; exit 75; }
label=$1; J=$R/$2/julia; LIB=$R/${3:-wt/m391r-tw}; DEP=$R/wt/s475r-depot-cover-$label; PK=$DEP/pkgs; mkdir -p $PK $DEP/out
export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH=$PK:@stdlib
ln -sfn $LIB $PK/TraitWorld; ln -sfn $H/../m368/prog/pkgs/MD $PK/MD
L=$H/logs/cover-$label${ONLY:+-part}.log
echo "# cover $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $2 $(git -C $R/$2 log -1 --format=%h)$(git -C $R/$2 diff --quiet HEAD || echo +dirty) library $(git -C $LIB log -1 --format=%h)" > $L
rows=$($J --startup-file=no -e 'include(ARGS[1]); foreach(p -> println(p[1]), ROWS)' $H/../s475/prog/rows.jl | grep -E "${ONLY:-.}")
# a package per row: its six functions, their callers, no call
$J --startup-file=no -e 'include(ARGS[1]); for (n, r) in ROWS
    P = "PR_" * replace(n, "-" => "_"); d = joinpath(ARGS[2], P, "src"); mkpath(d); i = findfirst(p -> p[1] == n, ROWS)
    write(joinpath(ARGS[2], P, "Project.toml"), "name = \"$P\"\nuuid = \"5d3a52b0-4c1e-4f7a-9b35-2a0c4751$(lpad(i, 4, "0"))\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14\"\nMD = \"5d3a52b0-4c1e-4f7a-9b35-2a0c36800001\"\n")
    write(joinpath(d, "$P.jl"), "module $P\nusing TraitWorld, MD\n" * join(["export $F, $(F)_D, $(F)_S, $(F)_W, $(F)_R, $(F)_I\n" * join(defs(r, F), "\n") for F in FW], "\n") * "\nend\n")
end' $H/../s475/prog/rows.jl $PK
$J --startup-file=no -e 'using TraitWorld, MD' >> $L 2>&1
for n in $rows; do for w in session image; do echo "$n $w"; done; done | xargs -P ${PAR:-8} -L 1 bash -c 'timeout -k 5 150 nice -n 10 "$0" --startup-file=no --depwarn=no '$H'/../s475/prog/cover.jl $1 $2 '${GUARDS:+guards}' > '$DEP'/out/$1-$2 2>&1 || echo "  exit $? $1 $2" >> '$DEP'/out/$1-$2' $J
for w in session image; do for n in $rows; do grep -E '^cover:|^ERROR|signal|^  exit|^    entry' $DEP/out/$n-$w | head -${LINES_MAX:-12} | cut -c1-1200 >> $L; done; done
echo "# rows ok $(grep -c '^cover: .*  ok$' $L), wrong $(grep -c 'WRONG' $L), reflection $(grep -c REFLECTION $L), cold not as the rules say $(grep -c COLD $L), of $(grep -c '^cover:' $L)" >> $L
