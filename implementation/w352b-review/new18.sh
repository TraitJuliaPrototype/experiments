cd "$(dirname "$0")/../../../.."; P=wt/w352r-exp/implementation/w352b-review/probe.sh; hostname; export NOPRE=1 BUILDS=final
bash wt/w352r-exp/implementation/w352b-review/gates.sh final wt/w352c-julia n178 n179 n158 n91 n155 n156 n70 n122 &
bash $P left left3 call & bash $P left left3 pre & TH=2 bash $P left left3 task & TH=3 K=4 LINES=1 bash $P asked asked again 30 20 & TH=3 K=2 LINES=1 bash $P asked asked again 30 3 valid & LIMIT=200 K=4 bash $P natural natural 2000 60 & bash $P stay stay branch & wait
for t in 1 2 4; do TH=$((t+1)) K=3 LINES=60 bash $P pass-final pass $t 40 | grep -E 'median|exit [1-9]'; done
TH=7 K=8 PAR=4 LINES=3 bash $P final-shared threads shared 6 25 & TH=2 K=6 PAR=6 bash $P final-known known fold 30 5 & wait
