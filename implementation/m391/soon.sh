#!/bin/bash
# m391 (E-848): prog/soon.jl, every case.   [BUILDS=…] soon.sh
D=$(cd "$(dirname "$0")" && pwd); for c in ${CASES:-inference reflection check spin sleep wait init}; do for h in none once more; do K=${K:-3} TH=3,0 LIMIT=60 LINES=4 $D/probe.sh soon soon $c $h; done; done
