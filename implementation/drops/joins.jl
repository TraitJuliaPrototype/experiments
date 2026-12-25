# joins.jl <package,...>: the memberships each load declares, by what existed before the declaring package. The packages are loaded in the order given, dependencies one by one, as in lost.jl.
#   JOIN  <declaring package>  <what is new: nothing | type | set | both>  <count>
#   OLD   <declaring package>  <member>  <set>  <the declaration>     a type and a set that both existed, where the type was under the set only after the load: declared directly, through a new
#                                                                       set that lies under the old one, or by a family whose bound names a new type (`bound`)
# A name is new if its module's root is the declaring one (an extension is its own root). A member is new if a name in it is, a bound of its variables apart.
const ORDER = split(ARGS[1], ","); one(s, n = 150) = first(replace(string(s), r"\s+" => " "), n)
names!(o, @nospecialize(t), bounds) = (t isa UnionAll ? (bounds && (names!(o, t.var.lb, true); names!(o, t.var.ub, true)); names!(o, t.body, bounds)) : t isa Union ? (names!(o, t.a, bounds); names!(o, t.b, bounds)) :
    t isa Core.TypeofVararg ? (isdefined(t, :T) && names!(o, t.T, bounds)) : t isa DataType ? (push!(o, Base.moduleroot(t.name.module)); foreach(p -> names!(o, p, bounds), t.parameters)) : nothing; o)
rootsof(@nospecialize(x), bounds = false) = names!(Set{Module}(), x, bounds)
function memberships(); o = Method[]; Base.visit(m -> (m isa Method && Base.unwrap_unionall(m.sig).parameters[1] === typeof(Core.implements) && push!(o, m); nothing), Core.methodtable); o; end
function args(m)      # the set and the member of a membership's method, `implements(::Type{X}, ::Type{S})`, with the signature's variables around each
    p = Base.unwrap_unionall(m.sig).parameters; strip(x) = x isa DataType && x.name === Base.unwrap_unionall(Type).name ? x.parameters[1] : x
    wrap(x) = (s = m.sig; vs = TypeVar[]; while s isa UnionAll; push!(vs, s.var); s = s.body; end; for v in reverse(vs); x = Base.has_typevar(x, v) ? UnionAll(v, x) : x; end; x)
    (wrap(strip(p[2])), wrap(strip(p[3])))
end
under(@nospecialize(a), @nospecialize(b)) = a <: b
const known = IdSet{Method}(); foreach(m -> push!(known, m), memberships()); const tab = Dict{Any,Int}(); println("BEFORE\t", length(known))
import TOML; const MAN = TOML.parsefile(joinpath(dirname(Base.active_project()), "Manifest.toml"))["deps"]
function after(n, w0)
    new = [m for m in memberships() if !(m in known)]; sets = unique(Any[args(m)[1] for m in known])
    for m in new
        me = Base.moduleroot(m.module); set, mem = args(m); ns = me in rootsof(set); nt = me in rootsof(mem); nb = me in rootsof(mem, true)
        k = nt && ns ? "both" : nt ? "type" : ns ? "set" : "nothing"; tab[(nameof(me), k)] = get(tab, (nameof(me), k), 0) + 1; nt && continue
        for s in sets
            under(mem, s) && !Base.invoke_in_world(w0, under, mem, s) || continue
            println("OLD\t", nameof(me), "\t", one(mem), "\t", one(s), "\t", s == set ? "direct" : "through " * one(set, 60), nb ? "\tbound" : "")
        end
    end
    foreach(m -> push!(known, m), new)
end
function need!(out, n); n in out && return; haskey(MAN, n) || return; ds = get(MAN[n][1], "deps", String[]); for d in (ds isa Dict ? keys(ds) : ds); need!(out, d); end; n in out || push!(out, n); end
const LOADS = String[]; foreach(n -> need!(LOADS, String(n)), ORDER)
for n in LOADS; id = Base.PkgId(Base.UUID(MAN[n][1]["uuid"]), n); haskey(Base.loaded_modules, id) && continue; w0 = Base.get_world_counter(); Base.require(id); Base.invokelatest(after, n, w0); end
for (k, v) in sort!(collect(tab); by = x -> string(x[1])); println("JOIN\t", join(k, "\t"), "\t", v); end
println("SUM\tdeclared ", sum(values(tab)), ": new are ", join(["$k $(sum((v for (x, v) in tab if x[2] == k); init = 0))" for k in ("nothing", "type", "set", "both")], ", "))
