cd "$(dirname "$0")/../../../.."; P=wt/w352r-exp/implementation/w352b-review/probe.sh; hostname; export NOPRE=1 LIMIT=100
BUILDS="next fix final" bash $P surface surface note
export BUILDS="next fix final" K=2 PAR=3
for a in "0 100 idle" "1 100 first" "3 100 first" "7 100 first" "1 100 refl" "3 100 refl" "7 100 refl" "3 100 fail"; do set -- $a; TH=$(($1 + 1)) bash $P starve starve $a; done
K=4 PAR=2 BUILDS="next final" bash $P ccost ccost plain; K=4 PAR=2 BUILDS="next final" bash $P ccost ccost lib
