#!/bin/bash
# the oracles' trimmed build of one app (`tools/oracles/mbuilds.sh`), with this stage's library, the engine off.
#     tools-local/onnode.sh -c 4 -m 48G -t 1:30:00 -- bash wt/b5s1-exp/implementation/b5s1/mb.sh <table|report|plot|ode>
B=$(cd "$(dirname "$0")" && pwd); W=$(cd "$B/../../.." && pwd); R=$(cd $W/.. && pwd); source $R/env.sh > /dev/null 2>&1; export TW_ROOT=$R
D=$W/b5s1-depot-mb-$1; O=$B/logs/mb-$1; mkdir -p $D $O; python3 $B/env.py $R/experiments/implementation/w156/env_demo $W/b5s1-tw $D/env $R
sed "s#P=\$R/experiments/implementation/w156/env_demo#P=$D/env#; s#TraitWorld \$(rev \$R/TraitWorld)#TraitWorld \$(rev $W/b5s1-tw)#" $B/../../tools/oracles/mbuilds.sh > $D/mbuilds.sh
bash $D/mbuilds.sh $W/t527-julia $O $D $1; tail -1 $O/mbuilds.txt
