cd "$(dirname "$0")/../../../.."; O=wt/w352r-exp/implementation/w352b-review; P=$O/probe.sh; hostname; export NOPRE=1
BUILDS="vanilla" TH=8 K=3 PAR=3 LIMIT=60 LINES=2 bash $P lease lease 12 15 calls; BUILDS="vanilla" TH=8 K=3 PAR=3 LIMIT=60 LINES=2 bash $P lease lease 1 15; bash $O/leasegdb.sh
export BUILDS=final LIMIT=80 LINES=3
TH=8 K=4 PAR=2 bash $P hang-r hang 24 20 pfazsdbc & TH=8 K=2 PAR=1 bash $P hang-r hang 8 20 p & TH=4 K=4 PAR=2 bash $P hang-r hang 8 20 dc & TH=4 K=4 PAR=2 bash $P hang-r hang 12 20 s & wait
TH=2 K=4 PAR=2 bash $P hang-r hang 16 20 zafb & TH=3 K=8 PAR=6 bash $P hang-r hang 6 6 pfzdc load & TH=1 K=4 PAR=2 bash $P hang-r hang 6 20 rpfazsdbc & wait
