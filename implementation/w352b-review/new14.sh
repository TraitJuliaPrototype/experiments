cd "$(dirname "$0")/../../../.."; P=wt/w352r-exp/implementation/w352b-review/probe.sh; hostname; git -C wt/w352c-julia log -1 --format=%h
for b in final next fix w352; do BUILDS=$b bash $P warm stay nouse > /dev/null & done; wait; export NOPRE=1
( BUILDS=final TH=2 LIMIT=90 bash $P hang hang 4 5 pc & BUILDS=final TH=2 LIMIT=90 bash $P hang hang 5 8 pfarzsdbc & for w in first queue again; do BUILDS="next w352 fix final" TH=3 LIMIT=60 bash $P chkwait chkwait $w & done
for w in note none; do BUILDS="next fix final" bash $P surface surface $w & done; BUILDS="next final" bash $P refl2 refl2 & BUILDS=final TH=3 bash $P starve starve 2 40 first & wait ) 
