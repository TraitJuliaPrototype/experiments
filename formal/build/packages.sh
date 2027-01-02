#!/bin/bash
# The smallest case of each fault of the check as a precompiled package (E-1031): logs/packages.log     tools-local/onnode.sh -c 4 -t 0:30:00 -- <this>
source "$(dirname "$0")/common.sh"; P=$S/pkgs; rm -rf $P; mkdir -p $P
id=$(sed -n 's/^uuid *= *"\(.*\)"/\1/p' $LIB/Project.toml); k=0; declare -A ids
pkg() { # <name> <deps> <body>: a fully typed package
  k=$((k+1)); ids[$1]=$(printf '00000000-0000-4000-8000-%012d' $k); mkdir -p $P/$1/src
  { echo "name = \"$1\""; echo "uuid = \"${ids[$1]}\""; echo 'version = "0.1.0"'; echo '[deps]'; echo "TraitWorld = \"$id\""; for d in $2; do echo "$d = \"${ids[$d]}\""; done; } > $P/$1/Project.toml
  { echo "module $1"; echo "using TraitWorld$(for d in $2; do echo -n ", $d"; done)"; echo "@enforce_fully_typed @trait_module"; echo "$3"; echo end; } > $P/$1/src/$1.jl
}
XY='export M, N, X, Y, Vec, op, oy, f, g
struct M end
struct N end
struct Vec{T}; a::T; b::T; end
@trait X begin op(x::X)::M end
op(x::M)::M = x
@implement X M
@trait Y begin oy(x::Y, y::Self)::M end
oy(x::N, y::N)::M = M()
@implement Y N'
pkg F1310 "" 'export g, f
function g(v::Vector{T}, x::T)::Int where {T}; length(v); end
function f(v::Vector{T})::Int where {T<:Union{Int,Float64}}; g(v, 1); end'
pkg F1312a "" "$XY
function f(x::T)::X where {T<:Y}; x; end"
pkg F1312b "" "$XY
function f(x::N)::Dynamic{X}; x; end"
pkg F1313 "" "$XY
@implement X Vec{T} where {T}
function f(x::T)::M where {T<:X}; op(x); end"
pkg F1311a "" "$XY
function g(x::Dynamic{X})::M; M(); end
function f(x::X)::M; g(x); end"
pkg F1311b "" "$XY
op(x::Vec{M})::M = M()
@implement X Vec{M}
function g(x::T, y::T)::M where {T}; M(); end
function f(x::X, y::X)::M; g(x, y); end"
pkg F1311c "" "$XY
function g(x::T)::T where {T}; x; end
function g(x::X)::Dynamic{X}; Dynamic{X}(x); end
function f(x::T)::T where {T}; g(x); end"
pkg F1314 "" "$XY
function g(x::T)::T where {T}; x; end
function g(x::Union{M,N})::Union{M,N}; M(); end
function f(x::T)::T where {T}; g(x); end"
pkg F1319 "" "$XY
function g(x::M, y::T)::M where {T}; x; end
function g(x::T, y::M)::M where {T}; y; end
function f(x::T, y::M)::M where {T}; g(x, y); end"
T='@trait Z begin oz(x::Z)::K end'
pkg P1315 "" "export K, L, Z, oz
struct K end
struct L end
$T
oz(x::L)::K = K()
@implement Z L"
pkg Q1315 "P1315" 'import P1315: oz
export J
struct J end
oz(x::J)::K = K()
@implement Z J'
pkg P1318 "" "export K, Z, oz
struct K end
@trait Z begin oz(x::Z, y::Self)::K end
oz(x::K, y::K)::K = x
@implement Z K"
pkg Q1318 "P1318" 'export f
function f(x::Dynamic{Z})::K; oz(x, x); end'
export JULIA_LOAD_PATH="@:$P:@stdlib"
call() { echo "== $1: $2"; $J -e "using TraitWorld
try @eval using $1${5:+, $5}; println(\"   loads\") catch e; println(\"   does not load: \", first(split(sprint(showerror, e), '\n'), 1)[1]) end
$3
" 2>&1 | grep -v "^ *\(@\|Stacktrace\|\[\)" | cut -c1-420 | awk 'NF' | head -${4:-14}; }
run() { echo "try r = Base.invokelatest(() -> $1); println(\"   $2 gives \", r) catch e; println(\"   $2 raises \", first(replace(sprint(showerror, e), '\n' => \" | \"), 170)) end"; }
{ header
call F1310 "a variable bounded by a union" "$(run 'F1310.f([1.5])' 'f([1.5])')"
call F1311a "a value known by X at a method for its box" "$(run 'F1311a.f(F1311a.M())' 'f(M())')"
call F1311b "two values known by X at a method for two of one type" "$(run 'F1311b.f(F1311b.M(), F1311b.Vec(F1311b.M(), F1311b.M()))' 'f(M(), Vec(M(), M()))')"
call F1311c "a narrower method gives a box" "$(run 'F1311c.f(F1311c.M())' 'f(M())')"
call F1312a "a value known by Y where X is asked" "$(run 'F1312a.f(F1312a.N())' 'f(N())')"
call F1312b "a value not in X into a box of X" "$(run 'F1312b.f(F1312b.N())' 'f(N())')"
call F1313 "a family without its method" "$(run 'F1313.f(F1313.Vec(F1313.M(), F1313.M()))' 'f(Vec(M(), M()))')"
call F1314 "a narrower method at a union" "$(run 'F1314.f(F1314.N())' 'f(N())')"
call F1319 "two methods tie" "$(run 'F1319.f(F1319.M(), F1319.M())' 'f(M(), M())')"
call Q1315 "a second package adds a member" "$(run 'P1315.oz(Q1315.J())' 'oz(J())')" 14 P1315
call Q1318 "a box that the code names, in a second package" "$(run 'Q1318.f(Dynamic{P1318.Z}(P1318.K()))' 'f(box)')" 14 P1318
} > $H/logs/packages.log 2>&1
