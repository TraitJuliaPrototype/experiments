# source this: the two sides of part 2, the rule in the compiler. ARM=mem (default): this stage's trees; ARM=keep: the base, stage keep's at the commit
# this stage began from; ARM=drops: the base of the sizes and times, `next` c6ebde54d0 with keep's library (both read only; the depot and the work space are this stage's)
R=/p/projects/coen/julia-trait-bound; export ARM=${ARM:-mem} MODES=built MEM=built
case $ARM in mem) export ROOT=$R/wt/mem-root;; keep|drops) export ROOT=$R/wt/mem-base-root;; esac
export JULIA_TREE=$R/wt/$ARM-julia LIBRARY=$R/wt/$([ $ARM = drops ] && echo keep || echo $ARM)-tw
