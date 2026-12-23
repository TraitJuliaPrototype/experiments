cd "$(dirname "$0")/../../../.."; P=wt/w352r-exp/implementation/w352b-review/probe.sh; hostname; export NOPRE=1 PAR=4 LIMIT=100
( BUILDS=final; export BUILDS
TH=1 K=3 bash $P hang hang 6 20 pfarzsdbc & TH=2 K=4 bash $P hang hang 12 20 pfarzsdbc & TH=8 K=4 PAR=2 bash $P hang hang 24 20 pfarzsdbc & TH=4 K=4 PAR=2 bash $P hang hang 8 20 rzac & 
TH=4 K=4 PAR=2 bash $P hang hang 8 20 dc & wait
TH=3 K=6 PAR=6 bash $P hang hang 6 6 pfrdc load & TH=4 K=4 PAR=2 bash $P hang hang 12 20 sr & TH=8 K=3 PAR=2 bash $P hang hang 8 20 p & TH=8 K=3 PAR=2 bash $P hang hang 8 20 bz & wait )
