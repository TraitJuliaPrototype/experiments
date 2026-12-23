P=wt/w352r-exp/implementation/w352b-review/probe.sh; export NOPRE=1
BUILDS=r TH=3 K=4 bash $P intr3 intr3 300 6 state & BUILDS="next w352 fix" TH=3 K=4 bash $P intr3 intr3 300 6 & BUILDS="next w352 fix" TH=3 K=4 bash $P intr3 intr3 20 6 & wait
