#!/bin/bash
# m391: every table of the README on the built fix, a job each on the compute nodes.   final.sh   (from the login node; logs/<name>.log)
cd "$(dirname "$0")"; H=$PWD; R=$H; while [ ! -f $R/env.sh ]; do R=$(dirname $R); done; cd $R; M=${H#$R/}; mkdir -p wt/m391-depot
bg() { local n=$1 c=$2; shift 2; setsid nohup tools-local/onnode.sh -c $c -m $((c*3))G -t 1:00:00 -- bash -c "cd $M; $*" > wt/m391-depot/f-$n.out 2>&1 & }
bg pts 48 'BUILDS=fix SC="block func pass refl gen decl plain prefl pblock" ./points.sh run points-fix'
bg i3 48 'export IP_CTL=global LIMIT=200 K=24; for n in 20 300; do BUILDS=fix TH=3 ./probe.sh intr3-fix intr3 $n 6 state; TH=2 ./probe.sh intr3-two-threads intr3 $n 6 state; done'
bg i2 48 'export LIMIT=200 K=24; for g in 7 40; do BUILDS=fix TH=3 ./probe.sh intr2-fix intr2 15 $g; done; TH=1 ./probe.sh intr2-one-thread intr2 15 40; TH=2 ./probe.sh intr intr 15 40'
bg i4 64 'BUILDS=fix LIMIT=200 K=96 TH=4,0 ./probe.sh intr4-fix intr4 300 6; LIMIT=200 K=48 TH=4,0 ./probe.sh intr4-control intr4 300 -2'
bg sto 16 'BUILDS=fix N=200 AFTER=2000 ./stale.sh stale-fix; ./throws.sh throws; ./exithook.sh exithook'
bg soon 16 './soon.sh'
bg cost 8 './instr.sh instr; N=15 ./cost.sh cost'
bg gates 16 'BUILDS=next N=2 GATES="n203 n204 n205 n206" ./gates.sh gates; BUILDS=vanilla GATES="n205 n206" ./gates.sh gates; BUILDS=fix N=10 GATES="n203 n204 n205 n206" ./gates.sh gates'
bg load 24 'BUILDS="vanilla next fix" ./load.sh load; K=48 STEP=2 BUILDS="vanilla next fix fix fix fix" ./exit.sh exit'
bg work 48 'PAR=20 ./worker.sh worker-plain PV $(seq -s" " 0.6 0.065 3.8); PAR=20 BUILDS="next fix" ./worker.sh worker-members PI $(seq -s" " 0.6 0.065 3.8)'
bg base 16 './base.sh base'
bg npts 64 'rm -f logs/points-next.log; export P=48; SC="block func pass refl gen decl plain prefl pblock" ./points.sh run points-next'
bg nint 48 'rm -f logs/intr[234]-next.log; export BUILDS=next LIMIT=200 K=24; for n in 20 300; do TH=3 ./probe.sh intr3-next intr3 $n 6 state; done; for g in 7 40; do TH=3 ./probe.sh intr2-next intr2 15 $g; done; TH=4,0 ./probe.sh intr4-next intr4 300 6'
