#!/bin/bash
# finding 982: a package's dependencies as the library reads them, by a script and at a prompt; logs/deps.log     tools-local/onnode.sh -c 4 -m 20G -t 30:00 -- bash <this>
export DSET=deps; source "$(dirname "$0")/common.sh"; cd $TMPDIR; mkdir -p deps-pkgs/Dated/src; export JULIA_LOAD_PATH="@:$TMPDIR/deps-pkgs:@stdlib"
printf 'name = "Dated"\nuuid = "5b0a6d0e-7c39-4a56-9c67-319319319319"\nversion = "0.1.0"\n[deps]\nDates = "ade2ca70-3891-5945-98fb-dc099432e06a"\n' > deps-pkgs/Dated/Project.toml; printf 'module Dated\nusing Dates\nend\n' > deps-pkgs/Dated/src/Dated.jl
{ header; echo "== a script"; $J --project=$WORK $AH/probes/deps.jl 2>/dev/null; echo "== a prompt"; printf "#-- 1\ninclude(\"$AH/probes/deps.jl\")\n" > deps-in.jl
python3 -I $I/sch/prompt.py --log deps-o.txt deps-in.jl -- $J --banner=no --history-file=no --project=$WORK > /dev/null 2>&1; grep -a "^DEPS\|^DATES" deps-o.txt; } > $AH/logs/deps.log 2>&1; cat $AH/logs/deps.log
