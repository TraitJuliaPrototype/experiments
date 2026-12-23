P=wt/w352r-exp/implementation/w352b-review/probe.sh; export BUILDS=r; bash $P warm stay nouse >/dev/null; export NOPRE=1
for a in 0 1; do export EXTRA=W352R_ASK=$a
  bash $P askfix-$a left3 call & TH=3 K=3 bash $P askfix-$a asked again 30 20 & TH=3 bash $P askfix-$a asked first 30 20 &
  TH=3 K=2 LINES=60 bash $P askfix-$a pass 1 40 & TH=4 K=2 LINES=60 bash $P askfix-$a pass 2 40 & 
done
export EXTRA=W352R_ASK=0; TH=3 K=6 bash $P intr2 intr2 15 7 & 
wait
