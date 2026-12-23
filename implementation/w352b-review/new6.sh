P=wt/w352r-exp/implementation/w352b-review/probe.sh; export NOPRE=1; HOOK="n142 n143 n144 n145 n146 n155 n156 n24 n70 n84 n90 n91 n92 n92b n98 n122 n130 n136 n137 n139 n140 n178 n179"
( EXTRA=W352R_ASK=1 bash wt/w352r-exp/implementation/w352b-review/gates.sh r wt/w352r-julia $HOOK & for b in next:julia-next w352:wt/w352-julia fix:wt/w352b-julia; do bash wt/w352r-exp/implementation/w352b-review/gates.sh ${b%%:*} ${b#*:} n178 n179 & done; wait )
export BUILDS=r EXTRA=W352R_ASK=1
TH=3 K=6 bash $P intr3-r intr3 300 6 state & TH=3 K=6 bash $P intr3-r intr3 20 6 state & 
bash $P askfix-1 left3 call & TH=3 K=3 bash $P askfix-1 asked again 30 20 & wait
for g in 5 50; do TH=2 K=6 PAR=6 bash $P known-r known fold 30 $g & done; TH=2 K=4 bash $P known-r known func 30 50 & wait
TH=3 K=3 LINES=60 bash $P pass-r pass 1 40 & TH=5 K=3 LINES=60 bash $P pass-r pass 4 40 & K=8 bash $P gcblocks-r gcblocks fail 200 & TH=4 K=4 bash $P threads-r threads refail 3 15 & wait
