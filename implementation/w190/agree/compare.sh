#!/bin/bash
# T-109 (3): the report's refusals against a real build's verifier errors, one by one. For each program of
# ../../w139/apps: `fully_typed(main, (Vector{String},)).refusals` in a session, and a trimmed build (w139/build.sh,
# julia-next, --trim=safe); each side's statements normalized (SSA numbers and module prefixes dropped), compared as
# multisets. Run on a compute node:
#     tools-local/onnode.sh -c 8 -t 01:00:00 -- bash experiments/implementation/w190/agree/compare.sh [apps…]
set -u
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../../.." && pwd)
apps=${*:-typed_trait ft_any_call ft_plain_hole ft_abstract_member ft_union bb_invokelatest bb_print_many bb_show_type}
LOG=$H/compare${TAG:+-$TAG}.log
echo "# T-109 (3) $(date -Is) | julia-next $(git -C $R/julia-next log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)$([ -z "$(git -C $R/TraitWorld status --porcelain --untracked-files=no)" ] || echo '*') | $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $LOG
# a statement as one line: SSA numbers, module prefixes, type annotations and whitespace dropped; distinct, sorted
norm() { sed -E 's/%[0-9]+/%/g; s/\b(Main|Base|Core)\.//g; s/::[^ ,)]+//g; s/[[:space:]]+//g' | sort -u; }
# the build's errors: each "Error #n: …" block up to its "Stacktrace:", joined into one line
builderrs() { awk '/^(Verifier e|E)rror #[0-9]+: /{if(s!="")print s; sub(/^(Verifier e|E)rror #[0-9]+: /,""); s=$0; on=1; next}
                   /^Stacktrace:/{if(on){print s; s=""; on=0}; next} on{s=s" "$0} END{if(on&&s!="")print s}' "$1"; }
for app in $apps; do
  (cd $R/TraitWorld && JULIA_PKG_OFFLINE=true $R/julia-next/julia -t 1 --startup-file=no --project=. -e '
     using TraitWorld
     include(ARGS[1])
     r = fully_typed(main, (Vector{String},))
     for x in r.refusals; println("REFUSAL ", replace(x, "\n" => " ")); end' "${APPS:-$R/experiments/implementation/w139/apps}/$app.jl" 2>&1) \
     | grep "^REFUSAL " | sed 's/^REFUSAL //' | norm > $H/$app.check
  APP_DIR=${APPS:-$R/experiments/implementation/w139/apps} NAME=w190-$app JULIA_TREE=julia-next TRIM=safe bash $R/experiments/implementation/w139/build.sh $app > /dev/null 2>&1; rc=$?
  builderrs $R/experiments/implementation/w139/logs/w190-$app.build.log | norm > $H/$app.build
  nc=$(wc -l < $H/$app.check); nb=$(wc -l < $H/$app.build)
  same=$(cmp -s $H/$app.check $H/$app.build && echo yes || echo NO)
  printf "%-20s | check %3d | build %3d (exit %s) | the same: %s\n" $app $nc $nb $rc $same | tee -a $LOG
done
