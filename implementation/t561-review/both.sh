#!/bin/bash
# both.sh <program>: its rows on the base and on the stage
H=$(dirname "$0"); for t in wt/s475r-julia2 wt/t561-julia; do TREE=$t PAR=${PAR:-24} bash $H/rows.sh $1 2>/dev/null; done
