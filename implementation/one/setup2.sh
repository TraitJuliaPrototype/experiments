#!/bin/bash
# part 1b: the root at the heads after the merge of `own`: everything by `git archive`, for R's checkouts move on
R=/p/projects/coen/julia-trait-bound; O=/p/tmp/$USER/tw/one; mkdir -p $O/root2/work $O/tmp; cd $O/root2
for l in env.sh .julia-depot julia-next julia-vanilla julia-1.13 tools-local forks; do ln -sfn $R/$l $l; done
cp $R/wt/turn-root/work/*.{toml,csv} work/
ar() { rm -rf ./$1; mkdir $1; git -C $R/$1 archive $2 ${3:-} | tar x -C $1; echo $2 > $1/.head; [ -f $R/$1/Manifest.toml ] && [ ! -f $1/Manifest.toml ] && cp $R/$1/Manifest.toml $1/; true; }
# HEADS: the five heads in this order, then experiments' (default: after `own`; after `opt`: "e5f10ba 1167d9a 6e96d88 54c8492 aecc5dc eedc4625a")
set -- ${HEADS:-4a29fc0 0d513fd 932bb3f 4afcfe0 aecc5dc 9ff51136c}
ar TraitWorld $1; ar TraitTables $2; ar TraitCSV $3; ar TraitMakie $4; ar TraitDifferentialEquations $5; echo $6 > .experiments
rm -rf experiments; mkdir experiments; git -C $R/experiments archive $6 tools implementation/{comp,sch,w135,w156,w166,ne10} | tar x -C experiments
cp experiments/tools/oracles/env/tde/Manifest.toml TraitDifferentialEquations/
