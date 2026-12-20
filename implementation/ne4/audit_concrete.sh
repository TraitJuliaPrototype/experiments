#!/bin/bash
# The review of the new engine, A1's tool (ne4): every site of Julia's inference that reads a type's concreteness, layout
# or identity (the predicates below), with the function it is in, and whether the bounds check overrides that function.
# A site in a function not overridden is classified by hand in the README (reached only through an override, the
# optimizer, which the check does not run, or a place default deny must reach). Run on the login node: seconds.
#     implementation/ne4/audit_concrete.sh <julia tree> <bounds.jl> [files...]
J=${1:-wt/ne3-julia}; B=${2:-wt/ne4-tw/src/bounds.jl}; shift 2
P='isconcretetype|isdispatchelem|isconcretedispatch|isdispatchtuple|issingletontype|isbitstype|datatype_[a-z]+|fieldcount|typeintersect|tmeet|instanceof_tfunc|ismutabletype|isprimitivetype|singleton_type|is_isbitstype|isknowntype|is_mutation_free|has_concrete_subtype|issimplertype|isa_condition|egal_condition|isdefined_condition'
over=$(grep -oE 'function CC\.[a-zA-Z_!]+|^CC\.[a-zA-Z_!]+\(' "$B" | sed -E 's/function CC\.//; s/^CC\.//; s/\($//' | sort -u)
echo "the bounds check overrides: $(echo $over | tr '\n' ' ')"
for f in ${@:-abstractinterpretation.jl typeinfer.jl inferencestate.jl typelattice.jl typelimits.jl typeutils.jl abstractlattice.jl tfuncs.jl}; do
  awk -v F=$f -v P="$P" '
       /^(@inline |@nospecializeinfer |Base\.@constprop :[a-z]+ )*function [a-zA-Z_!0-9]+[({]/{s=$0; sub(/^.*function /,"",s); sub(/[({].*/,"",s); fn=s}
       /^[a-zA-Z_!0-9]+\(.*\) *=/{s=$0; sub(/\(.*/,"",s); fn=s}
       $0 ~ P && !/^ *#/ {print F":"NR": "fn}' "$J/Compiler/src/$f"
done | sort -u | awk -F': ' '{c[$2]++; l[$2]=l[$2]" "$1} END{for(k in c) print k"\t"c[k]"\t"l[k]}' | sort | while IFS=$'\t' read fn n lines; do
  if echo "$over" | grep -qx "$fn"; then s="overridden"; else s="-"; fi
  printf "%-40s %3d  [%s] %s\n" "$fn" "$n" "$s" "$(echo $lines | cut -c1-150)"
done
