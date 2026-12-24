# run.sh : the refusals of ux1's variants, w159's thirteen programs and comp's, asked of the base and of the stage; the table: refusals/table.py
#     tools-local/onnode.sh -c 24 -m 100G -t 1:00:00 -- bash <this> [base|stage]
which=${1:-stage}; R=/p/projects/coen/julia-trait-bound
[ $which = base ] && { export JULIA=$R/wt/ops-julia2/julia WORK=$R/wt/err-root-base/work DEPOT=$R/wt/err-depot-base:$R/.julia-depot; }
source $R/wt/err-exp/implementation/err/env.sh; L=$EH/logs/refusals-$which; mkdir -p $L; P=$TMPDIR/ablate
head_of > $L/head.txt; [ $which = base ] && git -C $R/wt/err-tw-base log -1 --format='TraitWorld %h' >> $L/head.txt
[ -d $P ] || python3 $EH/../ux1/ablate.py $P
cd $WORK; $J --startup-file=no --project=. -e 'using Pkg; Pkg.precompile()' > /dev/null 2>&1
ask() { $J --startup-file=no --project=$2 $EH/refusals/ask.jl $1 > $L/$(basename $1 .jl).log 2>&1; }; export -f ask; export J EH L
for f in $P/*.jl; do sed '/^let r = fully_typed/,$d' $f > $TMPDIR/ask-$which-$(basename $f); done
for f in $TMPDIR/ask-$which-*.jl; do b=$(basename $f); mkdir -p $TMPDIR/$which; mv $f $TMPDIR/$which/${b#ask-$which-}; done
{ for f in $TMPDIR/$which/*.jl; do echo $f .; done
  for a in typed_trait typed_plain vector_trait vector_plain dynamic_trait family_trait barrier_trait ft_union ft_abstract_result ft_plain_hole ft_any_call ft_abstract_member ft_many_members; do echo $EH/../w139/apps/$a.jl ../TraitWorld; done
} | xargs -P ${PAR:-6} -L 1 bash -c 'ask $0 $1'
# comp's program: its plain packages and its typed ones
export JT=$(dirname $J) LIB=$(cd $WORK/../TraitWorld && pwd -P) LOGS=$L WORK=$TMPDIR/comp-$which DB=$R/wt/err-depot-comp-$which
( source $EH/../comp/common.sh; python3 $H/setup.py $WORK $LIB; arm typed
  $J --project=$PROJ $EH/refusals/ask.jl $EH/../comp/plain/prog.jl > $L/comp-typed.log 2>&1 )
grep -c . /dev/null; for f in $L/*.log; do printf '%-32s %s\n' $(basename $f .log) "$(grep -a -m1 '^VERDICT\|^ERROR' $f)"; done > $EH/logs/refusals-$which.txt
