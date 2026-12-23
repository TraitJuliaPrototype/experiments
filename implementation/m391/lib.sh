# m391: sourced by the scripts. R the workspace, H this directory; tree <name>, envof <name>, shim <name>.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; mkdir -p "$H/logs"
tree() { case $1 in next) echo ${NEXT:-$R/wt/m368-julia};; vanilla) echo $R/julia-vanilla;; fix) echo $R/wt/m391-julia;; esac; }
envof() { local D=$R/wt/m391-depot/b-$1; mkdir -p $D/pkgs; ln -sfn $R/TraitWorld $D/pkgs/TraitWorld
  for p in RP RQ RA RB; do ln -sfn $H/../w352-review/prog/pkgs/$p $D/pkgs/$p; done
  for p in PI QI PV; do ln -sfn $H/prog/pkgs/$p $D/pkgs/$p; done
  echo "JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH=$D/pkgs:@stdlib"; }
warm() { [ $1 = vanilla ] || env $(envof $1) $(tree $1)/julia --startup-file=no -e 'using RP, QI' > /dev/null 2>&1; }
shim() { local t=$(tree $1) so=$R/wt/m391-depot/ip-$1.so lib; lib=$t/usr/lib/libjulia-internal.so.1.13
  [ $so -nt $lib ] && [ $so -nt $H/prog/intpoint.c ] || { gcc -O2 -shared -fPIC -fno-omit-frame-pointer -I $t/usr/include/julia -o $so.$$ $H/prog/intpoint.c && mv $so.$$ $so; }
  local o=; for s in jl_safepoint_pages jl_safepoint_enable_sigint jl_safepoint_consume_sigint 'i\?jl_signal_pending' member_checks_running member_asks jl_member_pending; do
    x=$(nm $lib | grep " $s\$" | head -1 | cut -d' ' -f1); [ -n "$x" ] && o=$o,$x; done
  echo "IP_SO=$so IP_OFF=${o#,}"; }
