#!/bin/bash
# FT-T1 (the review's §8): ODECore's report faults by kind and callee, two cold reports side by side (gt39.jl's logs).
#     bash fault_kinds.sh <log a> <log b>
k() { grep -oE "(refusal[^:]*: unresolved call: [^ (]+\(|nomethod: [^ (]+\(|boundary: rule [0-9]+|only raises|needs a method)" "$1" |
      sed -E 's/refusal \[[^]]*\]/refusal/; s/Opaque\{[0-9]+\}/O/g' | sort | uniq -c | sort -k2; }
diff <(k "$1") <(k "$2") | grep '^[<>]'
