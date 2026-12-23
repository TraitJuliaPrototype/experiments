# One function in every role, needed by the build's process and by the output (question (b), (c)). ROLES_ORDER:
# `none`: the process runs none of it; `before`: the script runs all of it; `init`: a module's `__init__` does, in the
# script and again at the program's start; `during`: a generator does, while the output is inferred.
const ORDER = get(ENV, "ROLES_ORDER", "none")
struct A{T}; x::T; end
const U = Union{A{Int},A{Float64},A{UInt8},A{Char},A{Int32},A{Nothing}}
@noinline f(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
@noinline v(a) = a.x isa Int ? 1 : a.x isa Float64 ? 2 : a.x isa UInt8 ? 3 : a.x isa Char ? 4 : a.x isa Int32 ? 5 : 6
Base.@constprop :aggressive @noinline cp(i::Int, k::Int) = k == 3 ? v(f(3)) : v(f(i))
@generated gen(::Val{N}, i::Int) where {N} = N > 2 ? :(v(f(i)) + $N) : :(v(f(i)) - $N)
@noinline isu(i::Int) = f(i) isa U                    # a constant for the output, not for a session
Base.@assume_effects :foldable @noinline fold(i::Int) = (s = 0; for k in 1:i; s += v(f(k)); end; s)   # run by the process
const SEEN = Ref(0)
mutable struct Obj; n::Int; end
note(o::Obj) = (SEEN[] += v(f(o.n)); nothing)
@noinline mk(n) = (finalizer(note, Obj(n)); nothing)
@noinline mk2(n) = (o = Obj(n); finalizer(note, o); finalize(o); nothing)
cb(i::Cint)::Cint = Cint(v(f(Int(i))))
@noinline viac(i) = ccall(@cfunction(cb, Cint, (Cint,)), Cint, (Cint,), i)
@noinline oc(i::Int) = (o = Base.Experimental.@opaque (x::Int) -> v(f(x)) + i; o(i))
@noinline inv(i::Int) = v(invoke(f, Tuple{Int}, i))
@noinline lat(i::Int) = v(Base.invokelatest(f, i)::U)
@noinline clo(i::Int) = (g = x -> v(f(x)) * i; sum(g, 1:i))
@noinline tsk(i::Int) = (t = Task(() -> (SEEN[] += v(f(i)); nothing)); schedule(t); wait(t); SEEN[])
@noinline srt(i::Int) = (xs = [6, 1, 5, 2]; sort!(xs; by = x -> v(f(x)) * (i > 0 ? -1 : 1)); xs[1] * 1000 + xs[2] * 100 + xs[3] * 10 + xs[4])
@noinline tr(i::Int) = try v(f(i)) == 6 ? throw(ArgumentError("six")) : v(f(i)) catch e; e isa ArgumentError ? -6 : -1 end
function all_roles(n::Int, tasks::Bool = true)     # (a generator may start no task)
    SEEN[] = 0
    s = 0
    for i in n:n+5
        s = 7s + v(f(i)) + cp(i, 3) + gen(Val(2), i) + gen(Val(3), i) + (isu(i) ? 1 : 0) + Int(viac(i)) + oc(i) + inv(i) + lat(i) + clo(i) + srt(i) + tr(i)
        mk2(i)
    end
    return s + fold(5) * 10^9 + SEEN[] * 10^6 + (tasks ? tsk(n) : 0)
end
module Ini
    const HOW = Main.ORDER == "init"
    const GOT = Ref(0)
    __init__() = (HOW && (GOT[] = Main.all_roles(1)); nothing)
end
@generated function during(x::Int)
    ORDER == "during" && Core.Compiler.closed_build() && Core.println(Core.stderr, "process, while the output is inferred: ", all_roles(1, false))
    return :x
end
ORDER == "before" && Core.println(Core.stderr, "process, in the script: ", all_roles(1))
function (@main)(args::Vector{String})::Cint
    n = length(args) + 1
    println(Core.stdout, "answer ", all_roles(during(n)), " init ", Ini.GOT[], " value ", v(f(n + 2)))
    return 0
end
