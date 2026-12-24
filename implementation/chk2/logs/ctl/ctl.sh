# ctl.sh <lib> <julia> : comp's trimmed program and first result with a control library
W=/p/projects/coen/julia-trait-bound/wt; export JT=$W/$2 LIB=$W/$1 LOGS=$W/chk2-comp-logs/ctl-$1-$2 WORK=$W/chk2-ctl-work-$1-$2 DB=$W/chk2-ctl-depot-$1-$2; mkdir -p $LOGS $WORK $DB
C=$W/chk2-exp/implementation/comp; bash $C/trim.sh typed; ARMS=typed bash $C/ttfx.sh
