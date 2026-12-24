#!/bin/bash
# library.sh: a shared library with all it uses in one directory, called from a C program that is linked against it, alone
R=/p/projects/coen/julia-trait-bound; H=$R/wt/bin-exp/implementation/bin; O=$R/wt/bin-root/out/iconvlib; T=$(mktemp -d $R/wt/bin-tmp/lib-XXXX)
export JULIA_DEPOT_PATH=$R/wt/bin-depot-main:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/bin-tmp JULIA_LOAD_PATH=@:$R/wt/bin-exp/implementation/w135/env_jll:@stdlib
{ hostname; date -Is; $R/wt/ops-julia2/julia --startup-file=no --project=$R/wt/bin-root/work $H/library.jl $O; echo "build exit $?"
printf '#include <stdio.h>\nint iconv_version(int);\nint main(void) { int v = iconv_version(1); printf("libiconv %%d.%%d\\n", v >> 8, v & 255); return 0; }\n' | gcc -x c -o $T/caller - -x none $O/lib/iconvlib.so -Wl,--allow-shlib-undefined -Wl,-rpath,/app/lib
$H/alone.sh $O $T /work/caller; echo "alone: exit $?"; } > $H/logs/library.log 2>&1; rm -rf $T; cat $H/logs/library.log
