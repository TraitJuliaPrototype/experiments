#!/bin/bash
# plain Julia: answers that depend on the session, and a typejoin that ends or not by the name of its module.   plain-session.sh <julia>
q() { echo "$1"; timeout -s KILL 30 $J --startup-file=no -e "$1" || echo "  (does not end in 30 s, or fails)"; }; J=$1
q 'println("  ", Vector{Any} == Vector{Union{T,Int} where T})'
q 'Vector{Union{Type{T},T} where T}; println("  ", Vector{Any} == Vector{Union{T,Int} where T})'
for m in Main2 C; do q "module $m; abstract type X end; struct S end; t1 = Union{X,Vector{T},Union{Vector{<:T},UnionAll}} where T<:Int; t2 = Union{X,Vector{Union{T,S}},Vector{<:T}} where T<:Int; println(\"  \", typejoin(t1, t2)); end"; done
