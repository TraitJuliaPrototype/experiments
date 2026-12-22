P=wt/w352r-exp/implementation/w352b-review/probe.sh; export NOPRE=1; export LINES=2
for W in 0 3 8 15; do TH=3 K=2 bash $P asked-valid asked again 30 $W valid & done; wait
for a in 1 2; do export EXTRA=W352R_ASK=$a BUILDS=r; for W in 0 3 8 15; do TH=3 K=2 bash $P asked-valid asked again 30 $W valid & done; TH=3 K=3 bash $P askfix-$a asked again 30 20 & TH=3 K=2 bash $P askfix-$a pass 2 40 &  TH=1 bash $P askfix-$a left3 call & wait; done
