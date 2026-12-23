cd "$(dirname "$0")/../../../.."; P=wt/w352r-exp/implementation/w352b-review/probe.sh; hostname; export NOPRE=1
for w in note none; do BUILDS="next fix final" bash $P surface surface $w & done; BUILDS="next fix final" LINES=9 bash $P refl2 refl2 & 
BUILDS=final TH=2 LIMIT=90 bash $P hang hang 5 8 pfarzsdbc & BUILDS=final TH=3 bash $P starve starve 2 40 refl & wait
