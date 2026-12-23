cd "$(dirname "$0")/../../../.."; O=wt/w352r-exp/implementation/w352b-review; hostname
git -C wt/w352b-exp archive w352b implementation/m305 | tar x -C wt/w352r-depot/w352b-export
export BUILDS="next w352 fix cand2"; bash $O/probe.sh dep dep use & bash $O/probe.sh dep dep nouse & bash $O/gates.sh cand2c wt/w352c-julia n122 & wait
