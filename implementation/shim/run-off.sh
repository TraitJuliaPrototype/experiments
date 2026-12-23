set -e
R=/p/projects/coen/julia-trait-bound; export ARCH2=$R/wt/arch2-exp/implementation/arch2 SETTING=off
source $ARCH2/common.sh
cd /p/projects/coen/julia-trait-bound/wt/shim-work; timeout 900 $J --project=$LIB $1 > logs/$2.log 2>&1 || echo "exit $?" >> logs/$2.log
