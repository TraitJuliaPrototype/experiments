#!/bin/bash
# the root of this stage in /p/tmp: links, the environment of the ports' session (wt/turn-root/work), and the ports as they stood when the stage began
R=/p/projects/coen/julia-trait-bound; O=/p/tmp/$USER/tw/one; mkdir -p $O/root/work $O/tmp; cd $O/root
for l in env.sh .julia-depot julia-next julia-vanilla julia-1.13 tools-local TraitReport; do ln -sfn $R/$l $l; done
ln -sfn $R/wt/one-exp experiments; ln -sfn $R/wt/one-tw TraitWorld; cp $R/wt/turn-root/work/*.{toml,csv} work/
ar() { rm -rf ./$1; mkdir $1; git -C $R/$1 archive $2 | tar x -C $1; echo $2 > $1/.head; }
ar TraitTables 181e6f4; ar TraitCSV 17e2bbf; ar TraitMakie 4afcfe0; ar TraitDifferentialEquations c6bc275
