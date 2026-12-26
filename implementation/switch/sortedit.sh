#!/bin/bash
# sortedit.jl, engine on.     STAGE=base|switch tools-local/onnode.sh -c 4 -m 20G -t 20:00 -- bash <this>
export ENGINE=on; source "$(dirname "$0")/common.sh"; $J --project=$LIB $AH/sortedit.jl
