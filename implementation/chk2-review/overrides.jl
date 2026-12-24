# finding 704's proposal, its second half counted on plain packages (plain Julia, an environment of ordinary packages): each method a package adds to a function of
# Julia's, at a type of Julia's that holds a type of the package (`Vector{My}`, `Type{My}` left out), against what Julia's own method gives at the same signature.
#     julia --project=<env> overrides.jl <package…>
const PK = Module[]
# (a package of the manifest, a direct dependency or not)
import TOML
const MF = TOML.parsefile(joinpath(dirname(Base.active_project()), "Manifest.toml"))["deps"]
for n in ARGS
    try haskey(MF, n) ? push!(PK, Base.require(Base.PkgId(Base.UUID(MF[n][1]["uuid"]), n))) : println("not in the manifest ", n) catch e; println("not loaded ", n, " ", first(split(sprint(showerror, e), '\n'))) end
end
const CC = Core.Compiler
rootof(m) = Base.moduleroot(m)
const STD = Set(Symbol.(readdir(Sys.STDLIB)))
isjl(m) = (r = rootof(m); r === Base || r === Core || nameof(r) in STD)
names_own(t, d = 0) = d > 8 ? false : t isa Union ? names_own(t.a, d + 1) || names_own(t.b, d + 1) : t isa UnionAll ? names_own(t.var.ub, d + 1) || names_own(t.body, d + 1) : t isa TypeVar ? names_own(t.ub, d + 1) :
    t isa Core.TypeofVararg ? isdefined(t, :T) && names_own(t.T, d + 1) : t isa DataType ? !isjl(t.name.module) || any(p -> names_own(p, d + 1), t.parameters) : false
# a place whose own type is Julia's container (no `Type{…}`) and whose parameters name the package's type; no place is the package's type itself
head(p) = (u = Base.unwrap_unionall(p); u isa DataType ? u : nothing)
function kind(m)
    u = Base.unwrap_unionall(m.sig); u isa DataType || return :none
    f = u.parameters[1]; f isa DataType && isjl(f.name.module) && f.name !== Type.body.name || return :none
    ps = Any[Base.unwrapva(p) isa TypeVar ? Base.unwrapva(p).ub : Base.unwrapva(p) for p in u.parameters[2:end]]
    own = [p for p in ps if names_own(p)]
    isempty(own) && return :none
    all(p -> (h = head(p); h !== nothing && isjl(h.name.module) && h.name !== Type.body.name), own) ? :container : :own
end
function infer(m, sig, sp)
    w = Base.get_world_counter()
    r = try CC.typeinf_type(CC.NativeInterpreter(w), m, sig, sp) catch; nothing end
    return r === nothing ? Any : r
end
const N = Dict{Any,Int}(); const EX = Dict{Any,Vector{String}}()
seen = 0
const ALLM = IdDict{Any,Any}()
Base.visit(Core.methodtable) do m
    m isa Method || return
    isjl(m.module) && return
    k = kind(m); global seen += 1
    k === :container || (N[k] = get(N, k, 0) + 1; return)
    # (a lookup leaves out what a method that covers the call hides: all of the function's methods, the most specific of Julia's that takes the signature)
    F = Base.unwrap_unionall(m.sig).parameters[1]
    ms = [x for x in get!(() -> Base._methods_by_ftype(Tuple{F, Vararg{Any}}, nothing, -1, Base.get_world_counter()), ALLM, F) if x.method !== m && isjl(x.method.module) && m.sig <: x.method.sig]
    ms = [Core.MethodMatch(m.sig, ccall(:jl_type_intersection_with_env, Any, (Any, Any), m.sig, x.method.sig)[2], x.method, true) for x in ms]
    i = findfirst(x -> all(y -> y === x || Base.morespecific(x.method, y.method), ms), ms)
    v = if i === nothing; "Julia has no method for it"
    else
        o = infer(ms[i].method, m.sig, ms[i].sparams)
        e = ccall(:jl_type_intersection_with_env, Any, (Any, Any), m.sig, m.sig)
        n = infer(m, m.sig, e[2])
        n === Union{} ? "the new one raises" : o === Any ? "Julia's gives Any" : o === Union{} ? "Julia's raises" : n <: o ? "within" : typeintersect(n, o) === Union{} ? "disjoint" : "wider"
    end
    N[(k, v)] = get(N, (k, v), 0) + 1
    v in ("disjoint", "wider") && push!(get!(() -> String[], EX, v), string(rootof(m.module), ": ", first(string(m.sig), 200), "  new ", first(string(infer(m, m.sig, ccall(:jl_type_intersection_with_env, Any, (Any, Any), m.sig, m.sig)[2])), 80), "  Julia's ", first(string(infer(ms[i].method, m.sig, ms[i].sparams)), 100)))
end
println(VERSION, " packages asked ", length(PK), ", loaded ", length(Base.loaded_modules), ", their methods ", seen)
foreach(k -> println(k, "\t", N[k]), sort!(collect(keys(N)); by = string))
for (k, xs) in EX, x in first(sort(xs), 45); println(k, "\t", x); end
