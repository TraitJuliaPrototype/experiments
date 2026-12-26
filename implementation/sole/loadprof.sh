#!/bin/bash
# where the time of `using TraitWorld` goes, by arms: `perf` over the process at 5 kHz, the samples under the load, by the C function of the runtime. logs/loadprof.log
#     ARMS="turn-off sole-on" JTT=<julia for turn> tools-local/onnode.sh -c 2 -m 20G -t 0:30:00 -- bash <this>
H0=$(cd "$(dirname "$0")" && pwd); o=$H0/logs/loadprof.log; export DSET=cost-after
arm() { export STAGE=${1%-*} ENGINE=${1#*-}; [ $STAGE = turn ] && export JT2=$JTT || unset JT2; source $H0/common.sh; }
{ for a in ${ARMS:-turn-off sole-on}; do ( arm $a; header; T=$(mktemp -d)
    $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
    for i in 1 2 3; do $J --project=$LIB -e 't = @elapsed @eval using TraitWorld; println("LOAD '$a' ", round(t; digits = 3))'; done
    perf record -q -F 5000 -g -o $T/p $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1; perf record -q -F 5000 -g -o $T/q $J --project=$LIB -e '1' > /dev/null 2>&1
    for x in q p; do echo "## $a $([ $x = p ] && echo load || echo 'no load')"; perf report -i $T/$x --no-children --sort symbol -g none --stdio 2>/dev/null | grep -v "^#\|^$" | head -${TOP:-22}
      perf report -i $T/$x --children --sort symbol -g none --stdio 2>/dev/null | sed "s,  *-  *-  *$,,; s, *$,," | grep -E "jl_restore|_include_from_serialized|jl_insert|jl_activate|jl_method_table|register_restored|__init__|run_module_init|dlopen|dl_open|jl_recache|jl_verify|jl_load_dynamic|jl_init_restored|jl_apply_|insert_backedges|jl_pkgimage|jl_dump|sync_reloc|jl_image" | head -40
      perf script -i $T/$x 2>/dev/null | grep -c "cycles\|clock" ; done; rm -rf $T ); done; } > $o 2>&1
