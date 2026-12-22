# w352b-review: the first review's own programs on the fix, with that review's counts (364 to 367)
P=wt/w352r-exp/implementation/w352b-review/probe.sh; export BUILDS="${BUILDS:-fix}"; S=${S:-}
bash $P warm$S stay nouse > /dev/null; export NOPRE=1
K=8 bash $P gcblocks$S gcblocks fail 200 &
K=4 LIMIT=200 bash $P natural$S natural 2000 60 &
for w in warm cold; do bash $P bits$S bits $w & done
TH=2 K=4 bash $P pass$S pass 1 40 & TH=3 K=4 bash $P pass$S pass 2 40 & TH=5 K=2 bash $P pass$S pass 4 40 & TH=2 K=2 bash $P pass$S pass 0 40 & 
wait
for g in 5 50; do TH=2 K=6 PAR=6 bash $P known$S known fold 40 $g & done; TH=2 K=4 bash $P known$S known block 30 50 & TH=2 K=4 bash $P known$S known func 30 50 & 
wait
TH=4 K=4 bash $P threads$S threads refail 3 15 & TH=4 K=4 bash $P threads$S threads func 3 15 & TH=7 K=8 PAR=4 bash $P shared$S threads shared 6 25 & wait
