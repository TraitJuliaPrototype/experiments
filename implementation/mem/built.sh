# source this: the two sides of part 2, the rule in the compiler. ARM=mem (default): this stage's trees; ARM=keep: the base, stage keep's at the commit
# this stage began from (read only; the depot and the work space are this stage's)
R=/p/projects/coen/julia-trait-bound; export ARM=${ARM:-mem} MODES=built MEM=built
case $ARM in mem) export ROOT=$R/wt/mem-root;; keep) export ROOT=$R/wt/mem-base-root;; esac
export JULIA_TREE=$R/wt/$ARM-julia LIBRARY=$R/wt/$ARM-tw
