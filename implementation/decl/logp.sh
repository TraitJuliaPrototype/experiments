#!/bin/bash
# decl, criterion 5: LogP precompiled, then the same source in a session; logs/logp-<library>.log
#     [JT= LIB=] tools-local/onnode.sh -c 2 -m 16G -t 20:00 -- bash <this>
export SETTING=on; source "$(dirname "$0")/common.sh"; E=$DB/logp-$(basename $LIB); mkdir -p $E; unset JULIA_PKG_PRECOMPILE_AUTO; export JULIA_PKG_PRECOMPILE_AUTO=0
{ header; $J --project=$E -e 'using Pkg; Pkg.develop([PackageSpec(path = ARGS[1]), PackageSpec(path = ARGS[2])]; io = devnull)' $LIB $AH/LogP; $J --project=$E -e 'using TraitWorld'
  echo "== precompiled"; $J --project=$E -e 'try; Base.compilecache(Base.identify_package("LogP")); println("accepted"); catch; println("refused"); end' 2>&1 | grep -v "^ *\[\|^ *@\|^Stack" | cut -c1-300 | head -20
  echo "== in a session"; $J --project=$E -e 'try; include(ARGS[1]); println("accepted"); catch; println("refused"); end' $AH/LogP/src/LogP.jl 2>&1 | tail -5 | cut -c1-300; } > $AH/logs/logp-$(basename $LIB).log 2>&1; cat $AH/logs/logp-$(basename $LIB).log
