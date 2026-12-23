cd "$(dirname "$0")/../../../.."; O=wt/w352r-exp/implementation/w352b-review; P=$O/probe.sh; hostname; export NOPRE=1
BUILDS="next fix final" TH=8 K=3 PAR=3 LINES=8 bash $P conc conc 8 12
BUILDS="next fix final" TH=8 LIMIT=70 K=8 PAR=6 LINES=2 bash $P hang24 hang 24 20 pfarzsdbc
