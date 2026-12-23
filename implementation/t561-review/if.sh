#!/bin/bash
export TREE=wt/t561-julia PAR=3 SEEDS="101 132 147"; H=$(dirname "$0")
L="-L $(cd $H; pwd)/heldfix.jl" TAG=-heldfix bash $H/imagesL.sh 101 147; echo =====; L="-L $(cd $H; pwd)/heldctl.jl" TAG=-heldctl bash $H/imagesL.sh 101 147
