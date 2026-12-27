#!/bin/bash
# part 1b: the root at the heads after the merge of `own`: everything by `git archive`, for R's checkouts move on
R=/p/projects/coen/julia-trait-bound; O=/p/tmp/$USER/tw/one; mkdir -p $O/root2/work $O/tmp; cd $O/root2
for l in env.sh .julia-depot julia-next julia-vanilla julia-1.13 tools-local forks; do ln -sfn $R/$l $l; done
cp $R/wt/turn-root/work/*.{toml,csv} work/
ar() { rm -rf ./$1; mkdir $1; git -C $R/$1 archive $2 ${3:-} | tar x -C $1; echo $2 > $1/.head; [ -f $R/$1/Manifest.toml ] && [ ! -f $1/Manifest.toml ] && cp $R/$1/Manifest.toml $1/; true; }
ar TraitWorld 4a29fc0; ar TraitTables 0d513fd; ar TraitCSV 932bb3f; ar TraitMakie 4afcfe0; ar TraitDifferentialEquations aecc5dc
rm -rf experiments; mkdir experiments; git -C $R/experiments archive 9ff51136c tools implementation/{comp,sch,w135,w156,w166,ne10} | tar x -C experiments
cp experiments/tools/oracles/env/tde/Manifest.toml TraitDifferentialEquations/
