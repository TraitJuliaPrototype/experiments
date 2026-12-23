# m391-review: sourced by the scripts. tree <next|fix|rfix|vanilla>, envof <name>: a depot of its own, the packages linked.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; mkdir -p "$H/logs"
tree() { case $1 in next) echo $R/wt/m368-julia;; vanilla) echo $R/julia-vanilla;; fix) echo $R/wt/m391-julia;; rfix) echo $R/wt/m391r-julia;; m494) echo $R/wt/m494-julia;; esac; }
envof() { local D=$R/wt/m391r-depot/b-$1; mkdir -p $D/pkgs; ln -sfn ${TW:-$R/wt/m391r-tw} $D/pkgs/TraitWorld
  ln -sfn $H/../w352-review/prog/pkgs/RP $D/pkgs/RP
  for p in $(ls $H/prog/pkgs); do ln -sfn $H/prog/pkgs/$p $D/pkgs/$p; done
  echo "JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_LOAD_PATH=$D/pkgs:@stdlib"; }
warm() { env $(envof $1) $(tree $1)/julia --startup-file=no -e 'using SlowIO, SlowSpin, Quick; Sys.ARGS' > /dev/null 2>&1; [ $1 = vanilla ] || env $(envof $1) $(tree $1)/julia --startup-file=no -e 'using RP' > /dev/null 2>&1; }
off() { local lib=$(tree $1)/usr/lib/libjulia-internal.so.1.13 o= s x
  for s in jl_signal_pending member_checks_running member_asks jl_member_pending jl_emitted_roots jl_all_tls_states; do x=$(nm $lib | grep " i\?$s\$" | head -1 | cut -d' ' -f1); [ -n "$x" ] || x=0; o=$o,$x; done; echo "RV_OFF=${o#,}"; }
head_() { echo "# $1 | $(date -Is) $(hostname) load $(cut -d' ' -f1-2 /proc/loadavg)"; }
rev_() { $(tree $1)/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)'; }
