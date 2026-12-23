# The review of m368 (E-852): plain types, no set anywhere, no library: one line per pair of signatures with everything asked
# of it (both intersections with their static parameters, both subtypings, both orders), and one per function with the
# methods its warm and cold calls took. The lines are compared between vanilla v1.13.2, next and m368.
#     plain.jl <first seed> <trials>
using Random
include(joinpath(@__DIR__, "oracle.jl")); using .Oracle
abstract type PP end; abstract type QQ end; abstract type RR <: PP end; abstract type AV <: QQ end
struct A1 <: PP end; struct A2 <: QQ end; struct A4 <: RR end; struct V1 <: AV end; struct V2 <: AV end
struct Bx{T}; x::Int; end; Bx{T}() where {T} = Bx{T}(1)
struct Pr{A,B}; x::Int; end; Pr{A,B}() where {A,B} = Pr{A,B}(1)
const w = World(Dict(:A1 => :PP, :A2 => :QQ, :A4 => :RR, :RR => :PP, :V1 => :AV, :V2 => :AV, :AV => :QQ, :Int => :Signed, :Signed => :Integer, :Integer => :Real, :Real => :Number, :Float64 => :AbstractFloat, :AbstractFloat => :Real, :String => :AbstractString), Set{Symbol}(), Dict{Symbol,Set{Symbol}}())
const nm = (sets = [:PP, :QQ, :RR], conc = [:A1, :A2, :A4, :V1, :V2, :Int, :Float64, :String], abs = [:AV, :Number, :Integer])
ty(s) = Core.eval(Main, Meta.parse(s))
value(v) = v[1] == :n ? (v[2] == :Int ? "1" : v[2] == :Float64 ? "1.5" : v[2] == :String ? "\"s\"" : "$(v[2])()") : v[1] == :tup ? "(" * join(value.(v[2:end]), ",") * ",)" : v[2] == :Type ? src(v[3][2]) : "$(src(v))()"
hastype(v) = (v[1] == :app && v[2] == :Type) || (v[1] == :tup && any(hastype, v[2:end]))
isect(@nospecialize(a), @nospecialize(b)) = ccall(:jl_type_intersection_with_env, Any, (Any, Any), a, b)
out(f, a) = try Base.invokelatest(f, a...) catch e; nameof(typeof(e)) end
function trial(id)
    r = MersenneTwister(id); n = rand(r, 1:2); a = gensig(r, nm, n); b = gensig(r, nm, n); A = ty(sigtype(a)); B = ty(sigtype(b))
    println("P $id ", isect(A, B), " ", isect(B, A), " ", A <: B, B <: A, Base.morespecific(A, B), Base.morespecific(B, A), A == B)
    ms = [gensig(r, nm, n) for _ in 1:4]; F = "f$id"; ev(F) = foreach(k -> Core.eval(Main, Meta.parse(sigsrc(ms[k]; name = F) * " = $k")), eachindex(ms)); ev(F); res = Any[]
    Core.eval(Main, Meta.parse("w$id(r...) = $F(map(getindex, r)...)"))
    for i in 1:12
        vs = argtypes(r, w, nm, rnd(r, ms), n); any(v -> v[1] == :tup && hastype(v), vs) && continue
        v = Any[ty(value(x)) for x in vs]; f = Base.invokelatest(getglobal, Main, Symbol(F)); g = Base.invokelatest(getglobal, Main, Symbol("w$id"))
        push!(res, out(f, v), out(g, Any[Ref{Any}(x) for x in v]))
        i % 4 == 0 && (m = gensig(r, nm, n); push!(ms, m); Core.eval(Main, Meta.parse(sigsrc(m; name = F) * " = $(length(ms))")))
    end
    println("D $id ", join(res, " "))
end
redirect_stderr(devnull) do
    for id in parse(Int, ARGS[1]):(parse(Int, ARGS[1]) + parse(Int, ARGS[2]) - 1); try Base.invokelatest(trial, id) catch e; println("E $id ", split(sprint(showerror, e), '\n')[1]) end; end
end
