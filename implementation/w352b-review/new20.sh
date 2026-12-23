cd "$(dirname "$0")/../../../.."; O=wt/w352r-exp/implementation/w352b-review; P=$O/probe.sh; hostname; export NOPRE=1
BUILDS="vanilla next final" TH=8 K=6 PAR=5 LIMIT=60 LINES=2 bash $P lease lease 12 15
BUILDS="next fix final" TH=8 LIMIT=70 K=8 PAR=5 LINES=2 bash $P hang24-nor hang 24 20 pfazsdbc
