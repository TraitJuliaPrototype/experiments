#!/bin/bash
# m305 review (E-629), the third round: a generated function in a member's operation (gen0); the call left in code a
# run reaches (inl_a, inl_b, inl_fault) on the fix; gen0 and inl_fault on next.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd)
PLIMIT=120 bash $H/probes.sh fix3 wt/m305-julia gen0 inl_a inl_b inl_fault
PLIMIT=60 bash $H/probes.sh next3 julia-next gen0 inl_fault
