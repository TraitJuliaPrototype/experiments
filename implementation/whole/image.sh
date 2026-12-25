#!/bin/bash
# what makes the checked packages' images large with the engine on: the stage's images, and the same without the kept verdicts (`FTA2_CONTROL` set to a name of no
# control: `keeping()` is false), section by section; probes/image.jl on the first. logs/image.log
export ENGINE=on; source "$(dirname "$0")/common.sh"; O=$AH/logs/image.log; { header
sizes() { for p in ${3:-TraitTables TraitCSV TraitMakie}; do f=$(ls -t $1/compiled/v1.13/$p/*.so | head -1); echo "SIZE $2 $p $(stat -c %s $f) text $((16#$(readelf -SW $f | awk '$3==".text"||$2==".text"{for(i=1;i<=NF;i++) if($i==".text") print $(i+4)}'))) data $((16#$(readelf -SW $f | awk '{for(i=1;i<=NF;i++) if($i==".ldata") print $(i+4)}')))"; done; }
export JULIA_DEPOT_PATH=$W/whole-depot/image-keep:$R/.julia-depot:; rm -rf $W/whole-depot/image-*; $J --project=$WORK $AH/probes/image.jl 2>&1 | grep "KEPT\|CODE\|INST\|ERROR"; sizes $W/whole-depot/image-keep kept
export JULIA_DEPOT_PATH=$W/whole-depot/image-none:$R/.julia-depot: FTA2_CONTROL=nokeep; $J --project=$WORK -e 'using TraitTables' > /dev/null 2>&1; sizes $W/whole-depot/image-none none TraitTables
# (without its verdict kept, no package after TraitTables passes: "not yet")
export JULIA_DEPOT_PATH=$W/whole-depot/base-on; sizes $W/whole-depot/base-on base; } > $O 2>&1; cat $O
