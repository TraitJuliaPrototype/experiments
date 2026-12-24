# origin.jl: whose image could hold the code kept from the target program's check: by the modules its instance and everything
# it rests on name (method, types), "the library" (Julia and TraitWorld alone), "packages", "the session" (Main).
# And: what a check of a program that needs Julia alone leaves for the target program's.
include(joinpath(@__DIR__, "session.jl"))
include_string(Main, """
struct Row0
    name::String
    value::Float64
    n::Int
end
function plain(args::Vector{String})
    d = Dict{String,Vector{Float64}}()
    rows = Row0[]
    for l in eachline(args[1])
        p = split(l, ',')
        push!(rows, Row0(String(strip(p[1])), parse(Float64, p[2]), parse(Int, p[3])))
    end
    sort!(rows; by = r -> r.value)
    for r in rows; push!(get!(() -> Float64[], d, r.name), r.value); end
    for (k, v) in sort!(collect(d); by = first)
        println(k, ": ", round(sum(v) / length(v); digits = 3), " ", v, " ", (k, 1), " ", length(v) > 1 ? maximum(v) : nothing)
    end
    m = [Float64(i * j) for i in 1:3, j in 1:3]
    println(m * m); show(stdout, MIME("text/plain"), m); println()
    io = IOBuffer(); print(io, join([string(r.n; pad = 4) for r in rows], ", ")); println(String(take!(io)))
    open(args[2], "w") do f; for r in rows; println(f, r.name, ',', r.value); end; end
    @info "done" length(rows)
    return 0
end
""", "REPL[3]")
own(ci) = Float64(reinterpret(Float16, ci.time_infer_self))
function kept_of(k)
    out = Any[]; o = base
    Base.visit(Core.methodtable) do m
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                ci.owner === o && ci.max_world == typemax(UInt) && push!(out, ci)
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return out
end
const JULIA = IdSet{Any}(Any[Core, Base, TraitWorld])
rank(m::Module) = (r = Base.moduleroot(m); r === Main ? 2 : r in JULIA || Base.in_sysimage(Base.PkgId(r)) ? 0 : 1)
function rank(@nospecialize(t), seen = IdSet{Any}())
    t in seen && return 0
    push!(seen, t)
    t isa Union && return max(rank(t.a, seen), rank(t.b, seen))
    t isa UnionAll && return max(rank(t.var, seen), rank(t.body, seen))
    t isa TypeVar && return max(rank(t.lb, seen), rank(t.ub, seen))
    t isa DataType && return maximum(p -> rank(p, seen), t.parameters; init = rank(t.name.module))
    t isa Core.TypeofVararg && return isdefined(t, :T) ? rank(t.T, seen) : 0
    t isa Module && return rank(t)
    t isa Method && return rank(t.module)
    return isbits(t) || t isa Symbol || t isa String ? 0 : rank(typeof(t), seen)
end
function origins(kept)
    r = IdDict{Any,Int}(); at = IdDict{Any,Any}()
    for ci in kept; mi = CC.get_ci_mi(ci); at[mi] = ci; r[ci] = max(rank(mi.def), rank(mi.specTypes)); end
    changed = true
    while changed
        changed = false
        for ci in kept, e in ci.edges
            e isa Core.CodeInstance && !haskey(r, e) && (e = CC.get_ci_mi(e))
            x = e isa Core.CodeInstance ? r[e] : e isa Core.MethodInstance ? (haskey(at, e) ? r[at[e]] : max(rank(e.def), rank(e.specTypes))) : e isa Method ? rank(e.module) : e isa Type ? rank(e) : 0
            x > r[ci] && (r[ci] = x; changed = true)
        end
    end
    for (i, n) in enumerate(("Julia and the library alone", "packages", "the session"))
        cs = filter(c -> r[c] == i - 1, kept)
        println("  ", rpad(n, 30), lpad(length(cs), 6), " instances, ", round(sum(own, cs; init = 0.0); digits = 2), " s")
    end
end
const M3 = sigof(:plain)
# (KEPT=1: the library's image holds code kept, and the program of Julia alone is not asked about)
if get(ENV, "KEPT", "") == ""
    let (r, t) = ask(M3); println("a program of Julia alone: ", t, " ms, ", length(r.refusals), " refusals"); end
end
k0 = kept_of(nothing); origins(k0)
for i in 1:2
    let (r, t) = ask(M1); println("the target program: ", t, " ms"); end
    global k1 = kept_of(nothing); new = filter(!in(IdSet{Any}(k0)), k1); origins(new)
    if i == 1 && haskey(ENV, "NAMES")
        for c in first(sort(new; by = c -> -own(c)), 40); println("    ", round(1000own(c); digits = 1), " ms  ", CC.get_ci_mi(c).def.module, " ", first(string(CC.get_ci_mi(c).specTypes), 160)); end
        old = IdSet{Any}(CC.get_ci_mi(c) for c in k0)
        println("    of them with code kept before: ", count(c -> CC.get_ci_mi(c) in old, new))
    end
    global k0 = k1
end
