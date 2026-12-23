# gates.sh <label> <tree> <depot> <name>...
D=$TW_ROOT/wt/$3; export JULIA_DEPOT_PATH=$D:$TW_ROOT/.julia-depot: JULIA_PKG_OFFLINE=true; G=$TW_ROOT/wt/m368-exp/implementation; T=$2; L=$G/m368/logs/gates-$1.log; shift 3
echo "# gates $(date -Is) $(hostname) julia $T $(git -C $T log -1 --format=%h)$(git -C $T diff --quiet HEAD || echo +dirty) library $(git -C wt/ne8b-tw log -1 --format=%h)" > $L
for g in "$@"; do timeout 200 $T/julia --startup-file=no --project=wt/ne8b-tw $G/gates/$g.jl > /tmp/g-$$-$g 2>&1; rc=$?; echo "$g exit $rc: $(grep -m4 -E 'OK|Evaluated|ERROR|Error During|Expression' /tmp/g-$$-$g | tr '\n' '|' | cut -c1-500)" >> $L; rm -f /tmp/g-$$-$g; done; cat $L
