# the environment of the comp packages, typed: sets PROJ
export WORK=$O/comp-work DB=$O/comp-depot LOGS=$O/tmp; source $I/comp/common.sh; python3 -I $I/comp/setup.py $WORK $LIB; arm typed
