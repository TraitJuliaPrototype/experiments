# the environment of the comp packages, typed: sets PROJ. Same depot layout as comp/common.sh, on this stage's trees
export WORK=$U/comp-work DB=$U/comp-depot LOGS=$U/tmp; source $I/comp/common.sh; python3 $I/comp/setup.py $WORK $LIB; arm typed
