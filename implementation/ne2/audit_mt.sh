#!/bin/bash
# Open issue 318's pattern (H1): a transfer function of Julia's that reaches the method table other than through the
# generic function's call, so that the bounds check's rule for it (a test by methods is a fault) was never asked. Lists
# every site of Julia's inference that reads the method table (findall, findsup, find_method_matches, _methods_by_ftype),
# with the function it is in, and whether the bounds check overrides that function (or the call's entry,
# abstract_call_known, sets the frame for it). Run on the login node: seconds.
#     implementation/ne2/audit_mt.sh <julia tree> <bounds.jl>
J=${1:-julia-next}; B=${2:-wt/ne2-tw/src/bounds.jl}
over=$(grep -o 'function CC\.[a-z_A-Z!]*' "$B" | sed 's/function CC\.//' | sort -u)
echo "the bounds check overrides: $(echo $over | tr '\n' ' ')"
for f in abstractinterpretation.jl tfuncs.jl typeinfer.jl facts.jl; do
  awk -v F=$f '/^function [a-zA-Z_!]+\(/{match($0,/^function [a-zA-Z_!]+/); fn=substr($0,10,RLENGTH-9)}
       /find_method_matches\(|findall\(.*method_table|findsup\(|_methods_by_ftype\(/ && !/^ *#/ && !/^function /{print F":"NR": "fn}' "$J/Compiler/src/$f"
done | while IFS= read -r l; do
  fn=${l##*: }
  if echo "$over" | grep -qx "$fn"; then s="overridden"; else s="not overridden"; fi
  echo "$l  [$s]"
done
