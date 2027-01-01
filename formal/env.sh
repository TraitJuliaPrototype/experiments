# `source env.sh`: Lean 4.37.1 from the workspace, every cache in scratch, the build folder too. Nothing goes to the home directory.
_R=/p/projects/coen/julia-trait-bound; export FORMAL_TMP=${FORMAL_TMP:-/p/tmp/$USER/tw/formal}; mkdir -p $FORMAL_TMP/elan $FORMAL_TMP/lake
export ELAN_HOME=$FORMAL_TMP/elan LAKE_HOME=$_R/.lean LAKE_CACHE_DIR=$FORMAL_TMP/lake XDG_CACHE_HOME=$FORMAL_TMP/cache PATH=$_R/.lean/bin:$PATH
