# ne10 (E-898): every way a frame comes to run code. One small package per cell: what the check must say, what it says, what a run does.
#     julia --project=<TraitWorld> ways.jl [names…]      (one.sh ways.jl <label>)
# The owners: the module's own code; a package whose check passed (`DepC`: `d`, `K`, … read by its check, `h`, `hk` not: no
# entry reaches them); a package no check read (`PlainO`); Julia's. In every case that must be refused a run raises a
# `MethodError`, or runs code no check read (its run is then said to return, or to raise `NotFullyTypedError`).
# The last column: `HOLE` a refusal wanted and none given; `false refusal`; `gap` a right program refused as before, a known limit.
using TraitWorld
include(joinpath(@__DIR__, "..", "turn", "stated.jl"))
module PlainO
export some, Q, QK, kwp, PIt
some(x) = (Base.inferencebarrier(x > 5 ? "a" : 1) + 1; nothing)
struct Q; end
(q::Q)(x) = some(x)
struct QK; x::Int; end
Base.:(==)(a::QK, b::QK) = (some(a.x); true)
Base.show(io::IO, a::QK) = some(a.x)
Base.convert(::Type{QK}, x::Int) = (some(x); QK(x))
kwp(x; k = 1) = some(x)
struct PIt; end
Base.iterate(::PIt, s = 1) = (some(s); s > 2 ? nothing : (s, s + 1))
end
module DepC
using TraitWorld
@enforce_fully_typed @trait_module
export d, dtwice, K, Cal, dk, dk2, It, HOOK, dfw
d(x::Int)::Int = x + 1
d(x::Int, y::Int)::Int = x + y
bad(x::Int) = push!(Int[], "x")[1]
h(x::Int) = bad(x)                      # (no entry reaches it: read by no check)
hk(x::Int; k::Int = 1) = bad(k)
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
Base.isless(a::K, b::K)::Bool = a.x < b.x
Base.show(io::IO, a::K) = print(io, a.x)
dk(x::Int; k::Int = 1)::Int = x + k
dk2(x::Int, y::Int = 2; k::Int, j::Int = k)::Int = x + y + k + j
struct It; n::Int; end
Base.iterate(i::It, s::Int = 1)::Union{Nothing,Tuple{Int,Int}} = s > i.n ? nothing : (s, s + 1)
const HOOK = Any[]
dfw(f::Callable{Tuple{Int},Int}, x::Int; k::Int = 1)::Int = f(x) + k
end
const C = Any[]
# (`run`: the call made after the check; `want`: `:refuse`, `:pass`, `:gap`)
c(n, want, body, call = "e(1)") = push!(C, (n, want, body, call))
E1(ex) = "function e(x::Int)::Int\n    $ex\n    return 0\nend"
OWN = "bad(x::Int) = push!(Int[], \"x\")[1]\ngood(x::Int) = x + 1\n"
# a way, at a function `F` of one argument: the module's own (bad, good), a checked package's (`DepC.h`, `d`), one no check read, Julia's
function w(n, ex; pre = "", own = (:refuse, :pass), dep = (:refuse, :pass), plain = :refuse, julia = :pass)
    at(F) = E1(replace(ex, "FF" => F))
    c("$n/own-bad", own[1], OWN * pre * at("bad")); c("$n/own", own[2], OWN * pre * at("good"))
    c("$n/dep-unread", dep[1], pre * at("DepC.h")); c("$n/dep", dep[2], pre * at("d"))
    c("$n/plain", plain, pre * at("some")); c("$n/julia", julia, pre * at("abs"))
end
allgap = (own = (:refuse, :gap),); no = (own = (:refuse, :gap), dep = (:refuse, :gap), julia = :gap)
# --- called by the module's own code
w("call", "FF(x)"); w("splat", "t = (x,); FF(t...)"); w("splat-vec", "FF([x]...)"; own = (:refuse, :gap), dep = (:refuse, :gap), julia = :gap)
w("invoke", "invoke(FF, Tuple{Int}, x)"); w("invoke-method", "invoke(FF, which(FF, Tuple{Int}), x)"; no...)
w("atinvoke", "Base.@invoke FF(x::Int)")
w("latest", "Base.invokelatest(FF, x)"); w("atlatest", "Base.@invokelatest FF(x)"; no...); w("callatest", "Core._call_latest(FF, x)")
w("world", "Base.invoke_in_world(Base.get_world_counter(), FF, x)"; no...); w("worldtotal", "Core._call_in_world_total(Base.get_world_counter(), FF, x)"; no...)
w("unused", "FF(x); x > 1000 && return 1")
w("const", "FF(7)")
w("apply-const", "Core._apply_iterate(Base.iterate, FF, (7,))")
w("tuple-of-fns", "for f in (FF, FF); f(x); end"); w("union-of-fns", "f = x > 0 ? FF : abs2; f(x)"; own = (:refuse, :gap))
w("anyref", "r = Ref{Any}(FF); r[](x)"; no...); w("fnfield", "b = Bx(FF); b.f(x)"; pre = "struct Bx; f::Function; end\n")
c("fnfield-arg/own-bad", :refuse, OWN * "struct Bx; f::Function; end\ne(b::Bx)::Int = (b.f(1); 0)", "e(X_fnfield_arg_own_bad.Bx(X_fnfield_arg_own_bad.bad))"); c("opaque-arg/own-bad", :refuse, OWN * "struct Bo; f::Core.OpaqueClosure{Tuple{Int},Int}; end\nexport mk\nmk() = Bo(Base.Experimental.@opaque Tuple{Int}->Int y -> 1)\ne(b::Bo)::Int = b.f(1)", "e(X_opaque_arg_own_bad.mk())")
c("union-arg/plain", :refuse, "e(f::Union{typeof(some),typeof(abs)})::Int = (f(9); 0)", "e(some)"); c("fnarg-splat/own-bad", :refuse, OWN * "struct Bx; f::Function; end\ne(b::Bx, t::Tuple{Int})::Int = (b.f(t...); 0)", "e(X_fnarg_splat_own_bad.Bx(X_fnarg_splat_own_bad.bad), (1,))")
w("fnfield-splat", "b = Bx(FF); b.f((x,)...)"; pre = "struct Bx; f::Function; end\n"); w("tfield", "b = Bt(FF); b.f(x)"; pre = "struct Bt{F}; f::F; end\n")
w("closure", "g = y -> FF(y); g(x)"); w("callable", "Cl()(x)"; pre = "struct Cl; end\n(::Cl)(y::Int) = FF(y)\n")
c("callable-own/own-bad", :refuse, OWN * "struct Cl; end\n(::Cl)(y::Int) = bad(y)\n" * E1("Cl()(x)")); c("callable-own/own", :pass, OWN * "struct Cl; end\n(::Cl)(y::Int) = good(y)\n" * E1("Cl()(x)"))
filter!(q -> !startswith(q[1], "callable/"), C)
c("callable/plain", :refuse, E1("Q()(x)"))
w("finalizer", "r = Ref(x); finalizer(q -> FF(1), r)"; own = (:refuse, :gap), dep = (:refuse, :gap), julia = :gap); w("finalizer-dyn", "r = Ref(x); finalizer(Bx(FF).f, r)"; pre = "struct Bx; f::Function; end\n", no...)
w("opaque", "f = Base.Experimental.@opaque (y::Int) -> FF(y); f(x)"; own = (:refuse, :any), dep = (:refuse, :any), julia = :any)
w("opaque-field", "b = Bo(Base.Experimental.@opaque Tuple{Int}->Any y -> FF(y)); b.f(x)"; pre = "struct Bo; f::Core.OpaqueClosure{Tuple{Int},Any}; end\n", no...)
w("generated", "g(x)"; pre = "@generated g(y) = :(FF(y))\n"); filter!(q -> !startswith(q[1], "generated/"), C)
for (n, F, t) in (("own-bad", "bad", :refuse), ("own", "good", :pass), ("dep-unread", "DepC.h", :refuse), ("dep", "d", :pass), ("plain", "some", :refuse), ("julia", "abs", :pass))
    c("generated-body/$n", t, OWN * "@generated g(y) = :($F(y))\n" * E1("g(x)"))
    c("generator/$n", endswith(n, "bad") || n == "dep-unread" ? :refuse : :pass, OWN * "@generated function g(y)\n $F(1); :(y)\nend\n" * E1("g(x)"))
    c("default-arg/$n", t, OWN * "g(y::Int, z = $F(y)) = y\n" * E1("g(x)"))
end
c("generator-raises/own", :refuse, "@generated g(y) = push!(Int[], \"x\")\n" * E1("g(x)"))
c("generated-entry/own-bad", :refuse, "o(s::String)::Int = 1\n@generated e(x::T) where {T} = T === Int ? :(o(x)) : :(1)")
w("cfunction", "p = @cfunction(\$(FF), Any, (Int,)); ccall(p.ptr, Any, (Int,), x)"; own = (:refuse, :any), dep = (:refuse, :any), julia = :any)
w("cfunction-named", "p = @cfunction(ff_, Any, (Int,)); ccall(p, Any, (Int,), x)"; pre = "const ff_ = FF\n", own = (:refuse, :any), dep = (:refuse, :any), julia = :any); filter!(q -> !startswith(q[1], "cfunction-named"), C)
w("jlcall", "ccall(:jl_call1, Any, (Any, Any), FF, x)"; no...)
w("modify", "b = Bm(1); modifyfield!(b, :x, (a, y) -> (FF(y); a), x)"; pre = "mutable struct Bm; x::Int; end\n")
w("eval", "Core.eval(EM, :(FF_(1)))"; no...); filter!(q -> !startswith(q[1], "eval/"), C)
c("eval/own-bad", :refuse, OWN * E1("Core.eval(@__MODULE__, :(bad(1)))")); c("eval-own/own-bad", :refuse, OWN * E1("eval(:(bad(1)))"))
c("include-string/own-bad", :refuse, OWN * E1("include_string(@__MODULE__, \"bad(1)\")"))
c("init/own-bad", :refuse, OWN * "__init__() = (Base.inferencebarrier(true) || bad(1); nothing)\ne(x::Int)::Int = x"); c("init/own", :pass, OWN * "__init__() = (good(1); nothing)\ne(x::Int)::Int = x")
c("ccallable/own-bad", :refuse, OWN * "Base.@ccallable ccf(x::Int)::Int = bad(x)\ne(x::Int)::Int = x"); c("ccallable/own", :pass, OWN * "Base.@ccallable ccg(x::Int)::Int = good(x)\ne(x::Int)::Int = x")
# a call Julia's inference cuts
W3 = "w(t::Tuple{})::Int = 1\nw(t::Tuple{Int})::Int = 1\nw(t::Tuple{Int,Int})::Int = 1\nw(t::Tuple{Int,Int,Int})::Int = 1\n"
c("grow-unused/own-bad", :refuse, W3 * "p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : p((t..., 1), n - 1); 1)\ne(x::Int)::Int = p((), x)", "e(9)")
c("grow-used/own-bad", :refuse, W3 * "p(t::Tuple, n::Int)::Int = n <= 0 ? w(t) : p((t..., 1), n - 1)\ne(x::Int)::Int = p((), x)", "e(9)")
c("grow-unused2/own-bad", :refuse, W3 * "p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : q((t..., 1), n - 1); 1)\nq(t::Tuple, n::Int)::Int = (p((t..., 1), n - 1); 1)\ne(x::Int)::Int = p((), x)", "e(9)")
c("grow-splat/own-bad", :refuse, W3 * "p(n::Int, t...)::Int = (n <= 0 ? (w(t); return 1) : p(n - 1, t..., 1); 1)\ne(x::Int)::Int = p(x)", "e(9)")
c("grow-invoke/own-bad", :refuse, W3 * "p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : invoke(p, Tuple{Tuple,Int}, (t..., 1), n - 1); 1)\ne(x::Int)::Int = p((), x)", "e(9)")
c("grow-kw/own-bad", :refuse, W3 * "p(n::Int; t = ())::Int = (n <= 0 ? (w(t); return 1) : p(n - 1; t = (t..., 1)); 1)\ne(x::Int)::Int = p(x)", "e(9)")
c("grow-val/own-bad", :refuse, "struct B{T}; x::T; end\nw(t::B{Int})::Int = 1\nw(t::B{B{Int}})::Int = 1\nw(t::B{B{B{Int}}})::Int = 1\np(t::B, n::Int)::Int = (n <= 0 ? (w(t); return 1) : p(B(t), n - 1); 1)\ne(x::Int)::Int = p(B(1), x)", "e(9)")
c("grow-unused/own", :gap, "struct B{T}; x::T; end\np(t::B, n::Int)::Int = (n <= 0 ? (return 1) : p(B(t), n - 1); 1)\ne(x::Int)::Int = p(B(1), x)", "e(9)")
c("grow-used/own", :gap, "struct B{T}; x::T; end\np(t::B, n::Int)::Int = n <= 0 ? 1 : p(B(t), n - 1)\ne(x::Int)::Int = p(B(1), x)", "e(9)")
c("mutual/own", :pass, "p(n::Int)::Int = (n <= 0 && return 1; q(n - 1); q(n - 2))\nq(n::Int)::Int = (n <= 0 && return 1; p(n - 1); r(n))\nr(n::Int)::Int = n <= 0 ? 1 : p(n - 1) + q(n - 2)\ne(x::Int)::Int = p(x)")
c("mutual/own-bad", :refuse, OWN * "p(n::Int)::Int = (n <= 0 && return 1; q(n - 1); q(n - 2))\nq(n::Int)::Int = (n <= 0 && return 1; p(n - 1); r(n))\nr(n::Int)::Int = n <= 0 ? (bad(1); 1) : p(n - 1) + q(n - 2)\ne(x::Int)::Int = p(x)", "e(5)")
c("rec-unused/own", :pass, "p(n::Int)::Int = (n <= 0 && return 1; p(n - 1); 1)\ne(x::Int)::Int = p(x)")
c("unused-const/own-bad", :refuse, "mutable struct R; n::Int; s::String; end\nst(r::R, f::Symbol) = (setproperty!(r, f, \"one\"); nothing)\ne(x::Int)::Int = (st(R(1, \"\"), :n); 0)")
c("unused-const2/own-bad", :refuse, "pk(t::Tuple{Int,String}, i::Int) = t[i] + 1\ne(x::Int)::Int = (pk((1, \"a\"), 2); 0)"); c("unused-const2/own", :gap, "pk(t::Tuple{Int,String}, i::Int) = t[i] + 1\ne(x::Int)::Int = (pk((1, \"a\"), 1); 0)")
# --- given to code of Julia's
for (n, ex) in ("map" => "map(FF, [x])", "map-tuple" => "map(FF, (x,))", "foreach" => "foreach(FF, (x,))", "dot" => "FF.([x])", "any" => "sum(FF, [x])", "sort-by" => "sort([x, x]; by = FF)",
                "compose" => "(FF ∘ abs)(x)", "fix" => "g = Base.Fix1(map, FF); g([x])", "generator" => "[FF(i) for i in 1:x]", "do" => "map([x]) do i; FF(i); end", "ntuple" => "ntuple(FF, Val(2))", "invoke-map" => "invoke(map, Tuple{Any,Any}, FF, [x])",
                "map-any" => "map(FF, Any[x])", "ntuple-n" => "ntuple(FF, x)", "do-block-get" => "get!(() -> FF(x), Dict{Int,Any}(), 1)", "mapfn-any" => "foreach(Ref{Any}(FF)[], (x,))")
    own = (:refuse, :gap); clos = n in ("generator", "do", "do-block-get"); dyn = n in ("map-any", "ntuple-n", "mapfn-any")
    w("given-" * n, ex; own, dep = (:refuse, clos || dyn ? :gap : :pass), julia = dyn || clos ? :any : :pass)
end
w("task", "t = Task(() -> FF(x)); schedule(t); wait(t)"; own = (:refuse, :gap), dep = (:refuse, :gap), julia = :gap)
c("task-fn/plain", :refuse, "z() = 1\n" * E1("Task(Q())")); c("task-dep/dep", :gap, E1("Task(DepC.bad)")); w("spawn", "wait(Threads.@spawn FF(x))"; own = (:refuse, :gap), dep = (:refuse, :gap), julia = :gap)
c("timer/plain", :refuse, E1("Timer(some, 0.001)")); c("atexit/plain", :refuse, E1("atexit(some)")); c("hide/plain", :refuse, E1("r = Ref{Any}(some); foreach(r[], (x,))")); c("hide-fn/plain", :refuse, "struct Bx; f::Function; end\n" * E1("foreach(Bx(some).f, (x,))"))
c("hook/own-bad", :refuse, OWN * E1("push!(DepC.HOOK, bad)"))
# --- reached by a value's type
for (n, pre, ex) in (("eq", "K(1)", "VV in [VV]"), ("eqvec", "K(1)", "[VV] == [VV]"), ("show", "K(1)", "string(VV)"), ("sort", "K(1)", "sort([VV, VV])"), ("dict", "K(1)", "get(Dict(VV => 1), VV, 0)"))
    c("type-$n/dep", :pass, E1(replace(ex, "VV" => "K(x)")))
    n == "sort" || c("type-$n/plain", :refuse, "e(q::QK)::Int = (" * replace(ex, "VV" => "q") * "; 0)", "e(Main.PlainO.QK(9))")
    own = "struct OK; x::Int; end\nBase.:(==)(a::OK, b::OK)::Bool = BB\nBase.isless(a::OK, b::OK)::Bool = BB\nBase.show(io::IO, a::OK) = (BB; nothing)\n" * E1(replace(ex, "VV" => "OK(x)"))
    c("type-$n/own-bad", :refuse, OWN * replace(own, "BB" => "bad(1) == 1")); c("type-$n/own", :pass, OWN * replace(own, "BB" => "a.x == 1"))
end
c("type-convert/plain", :refuse, "e(q::Vector{QK})::Int = (q[1] = 9; 0)", "e([Main.PlainO.QK(9)])")
c("type-iterate/plain", :refuse, "e(q::PIt)::Int = (collect(q); 0)", "e(Main.PlainO.PIt())"); c("splat-iterate/plain", :refuse, "e(q::PIt)::Int = (tuple(q...); 0)", "e(Main.PlainO.PIt())"); c("splat-iterate/dep", :pass, E1("+(DepC.It(3)...)"))
c("for-iterate/plain", :refuse, "e(q::PIt)::Int = (for i in q; end; 0)", "e(Main.PlainO.PIt())"); c("for-iterate/dep", :pass, E1("for i in DepC.It(3); x += i; end"))
c("given-type/dep", :pass, E1("map(K, [x])")); c("given-type/plain", :pass, E1("map(QK, [x])"));      # (Julia's implicit constructor runs no code of the plain package: finding 730, stage chk4)
 c("type-sizeof/dep", :pass, E1("sizeof(K)")); c("type-vec/dep", :pass, E1("Vector{K}(undef, 0)"))
c("given-callable/plain", :refuse, E1("map(Q(), [x])")); c("given-callable/own-bad", :refuse, OWN * "struct Cl; end\n(::Cl)(y::Int) = bad(y)\n" * E1("map(Cl(), [x])")); c("given-callable/own", :gap, OWN * "struct Cl; end\n(::Cl)(y::Int) = good(y)\n" * E1("map(Cl(), [x])"))
c("push-callable/own", :any, OWN * "struct Cl; end\n(::Cl)(y::Int) = good(y)\n" * E1("push!(Cl[], Cl())"))
# --- keyword calls
c("kw-call/dep", :pass, E1("dk(x; k = 2)")); c("kw-call2/dep", :pass, E1("dk2(x; k = 2)")); c("kw-call3/dep", :pass, E1("dk2(x, 3; j = 4, k = 2)")); c("kw-default/dep", :pass, E1("dk(x)"))
c("kw-call/dep-unread", :refuse, E1("DepC.hk(x; k = 2)")); c("kw-call/plain", :refuse, E1("kwp(x; k = 2)")); c("kw-splat/dep", :pass, E1("nt = (; k = x); dk(x; nt...)"))
c("kw-wrongname/dep", :refuse, E1("dk(x; q = 2)")); c("kw-invoke/julia", :refuse, E1("invoke(sort, Tuple{Any}, [x]; rev = true)")); c("kw-invoke/dep", :gap, E1("invoke(dk, Tuple{Int}, x; k = 2)"))
c("kw-latest/julia", :pass, E1("Base.invokelatest(sort, [x]; rev = true)")); c("kw-atlatest/dep", :gap, E1("Base.@invokelatest dk(x; k = 2)"))
c("kw-call/own-bad", :refuse, OWN * "f(x::Int; k::Int = 1) = bad(k)\n" * E1("f(x; k = 2)")); c("kw-call/own", :pass, OWN * "f(x::Int; k::Int = 1) = good(k)\n" * E1("f(x; k = 2)"))
FW = "fw(f::Callable{Tuple{Int},Int}, x::Int; k::Int = 1)::Int = f(x) + k\n"
c("kw-box/own", :pass, FW * E1("fw(y -> y + 1, x; k = 2)")); c("kw-box-wrongname/own", :refuse, FW * E1("fw(y -> y + 1, x; q = 2)")); c("kw-box-wrongtype/own", :refuse, FW * E1("fw(y -> y + 1, x; k = \"a\")")); 
c("kw-box/dep", :gap, E1("dfw(y -> y + 1, x; k = 2)")); c("kw-box-wrongname/dep", :refuse, E1("dfw(y -> y + 1, x; q = 2)")); c("kw-box-wrongtype/dep", :refuse, E1("dfw(y -> y + 1, x; k = \"a\")")); 
c("box/own", :pass, FW * E1("fw(y -> y + 1, x)")); c("box/dep", :gap, E1("dfw(y -> y + 1, x)")); c("box-good/dep", :gap, OWN * E1("dfw(good, x)")); c("box-dep/dep", :pass, E1("dfw(d, x)"))
c("box/own-bad", :refuse, OWN * FW * E1("fw(bad, x)")); c("box/own-bad-dep", :refuse, OWN * E1("dfw(bad, x)")); c("box-abs/dep", :pass, E1("dfw(abs, x)"))
S1 = "o(s::String)::Int = 1\n"
kw(n, want, body, call) = c("kw-entry-$n", want, S1 * body, call)
kw("required/own-bad", :refuse, "e(x::Int; k::Int)::Int = o(k)", "e(1; k = 2)"); kw("required/own", :pass, "e(x::Int; k::String)::Int = o(k)", "e(1; k = \"a\")")
kw("union/own-bad", :refuse, "e(x::Int; k::Union{Int,String} = \"a\")::Int = o(k)", "e(1; k = 2)"); kw("union/own", :pass, "e(x::Int; k::Union{Nothing,String} = nothing)::Int = k === nothing ? 0 : o(k)", "e(1; k = \"a\")")
kw("untyped/own-bad", :refuse, "e(x::Int; k = \"a\")::Int = o(k)", "e(1; k = 2)"); kw("untyped/own", :pass, "e(x::Int; k = \"a\")::Int = k isa String ? o(k) : 0", "e(1; k = 2)")
kw("var/own-bad", :refuse, "e(x::Int; k::T = 1) where {T <: Base.Arithmetic} = k isa Int ? 1 : o(k)", "e(1; k = 2.0)"); kw("var/own", :pass, "e(x::Int; k::T = 1) where {T <: Base.Arithmetic} = 1", "e(1; k = 2.0)")
kw("trait/own", :pass, "e(x::Int; k::Base.Arithmetic = 1)::Int = 1", "e(1; k = 2.0)"); kw("typevar/own", :pass, "e(x::T; k::T) where {T} = 1", "e(1; k = 2)"); kw("typevar/own-bad", :refuse, "e(x::T; k::T) where {T} = o(k)", "e(1; k = 2)")
kw("default-uses/own-bad", :refuse, "e(x::Int; a = \"s\", b = o(a))::Int = b", "e(1; a = 2)"); kw("default-uses/own", :pass, "e(x::Int; a::String = \"s\", b::Int = o(a))::Int = b", "e(1; a = \"t\")")
kw("two/own-bad", :refuse, "e(x::Int; a::Int = 1, b::Int = 2)::Int = b > 2 ? o(a) : 1", "e(1; b = 3)"); kw("two/own", :pass, "e(x::Int; a::Int = 1, b::Int = 2)::Int = a + b", "e(1; b = 3)")
kw("defaults-pos/own-bad", :refuse, "e(x::Int, y::Int = 2; k::Int = 1, m::String = \"\")::Int = m == \"\" ? 1 : o(k)", "e(1; m = \"a\")"); kw("defaults-pos/own", :pass, "e(x::Int, y::Int = 2; k::Int = 1)::Int = k + y", "e(1; k = 3)")
kw("slurp/own-bad", :refuse, "e(x::Int; k...)::Int = isempty(k) ? 1 : o(x)", "e(1; a = 1)"); kw("slurp/own", :gap, "g(x::Int; a::Int = 1) = a\ne(x::Int; k...)::Int = g(x; k...)", "e(1; a = 1)")
kw("foreign/own-bad", :refuse, "struct F; x::Int; end\nBase.sort(f::F; rev::Bool = false)::Int = rev ? o(f.x) : 1\ne(x::Int)::Int = x", "sort(Main.X_kw_entry_foreign_own_bad.F(1); rev = true)"); kw("foreign/own", :pass, "struct F; x::Int; end\nBase.sort(f::F; rev::Bool = false)::Int = rev ? f.x : 1\ne(x::Int)::Int = x", "sort(Main.X_kw_entry_foreign_own.F(1); rev = true)")
kw("ctor/own-bad", :refuse, "struct F; x::Int; end\nexport F\nF(; a::Int = 1, b::String = \"\") = F(b == \"\" ? 1 : o(a))\ne(x::Int)::Int = x", "F(; b = \"a\")"); kw("kwdef/own", :gap, "Base.@kwdef struct F; a::Int = 1; b::String = \"\"; end\nexport F\ne(x::Int)::Int = F(; a = x).a", "F(; b = \"a\")")
kw("vararg/own-bad", :refuse, "e(xs::Int...; k::Int = 1)::Int = k > 1 ? o(k) : 1", "e(1; k = 2)"); kw("vararg/own", :pass, "e(xs::Int...; k::Int = 1)::Int = k", "e(1; k = 2)")
kw("internal/own", :pass, "g(x::Int; k = \"a\") = o(k)\ne(x::Int)::Int = g(x)", "e(1)")

want = ARGS
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
const T = Dict{String,Int}()
length(want) > 0 && get(ENV, "TR", "") == "1" && (ENV["FTA2_TRACE"] = "1")
for (n, exp, body, call) in C
    isempty(want) || any(a -> a == n || startswith(n, a * "/"), want) || continue
    M = "X_" * replace(n, r"[-/]" => "_")
    empty!(TraitWorld._REACHED_KEYS)        # (a case's own methods change nothing of an earlier case's)
    t0 = time()
    verdict, msg = try
        include_stated(Main, "module $M\nusing TraitWorld\nusing ..PlainO, ..DepC\n@enforce_fully_typed @trait_module\nexport e\n$body\nend")
        "pass", ""
    catch err
        err = unwrap(err)
        s = sprint(showerror, err)
        fs = err isa TraitWorld.PackageCheckError ? unique(f.kind for v in err.report.verdicts for f in v.faults) : []
        (isempty(fs) ? "ERROR" : :notyet in fs ? "not yet" : "refused"), replace(join(split(s, '\n')[(isempty(fs) ? 1 : 2):end], " / "), r"\s+" => " ")
    end
    dt = time() - t0
    run = verdict == "pass" ? (try Base.invokelatest(include_string, Main, "$M.$call"); "returns" catch err; string("raises ", nameof(typeof(unwrap(err)))) end) : "-"
    s = verdict == "ERROR" ? "ERROR" : verdict == "pass" ? (exp === :refuse ? "HOLE" : exp === :pass && startswith(run, "raises") ? "WRONG" : exp === :gap ? "passes (gap)" : run == "raises MethodError" ? "WRONG" : "ok") :
        exp === :pass ? "false refusal" : exp === :gap ? "gap" : "ok"
    T[s] = get(T, s, 0) + 1
    println(rpad(n, 30), rpad(exp, 8), rpad(verdict, 9), rpad(run, 27), rpad(s, 15), round(dt; digits = 2), " s  ", first(msg, 260)); flush(stdout)
end
println("total ", sum(values(T); init = 0), ": ", join([string(k, " ", v) for (k, v) in sort!(collect(T))], ", "))
