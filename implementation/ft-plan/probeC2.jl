# Probe C: (1) the calls of Core.throw_methoderror in the code a closed check compiles (rule 15's mechanism and cost);
#          (2) the session's run-time sites of Base's growth paths at an opaque and at Float64 (which sense rule 9 asks).
using TraitWorld
const CC = Base.Compiler
function census(name, f, argtypes; show = 6)
    sig = Base.signature_type(f, argtypes)
    base = TraitWorld._build_base()
    world = Base.get_world_counter()
    ms = Base._methods_by_ftype(sig, 1, world)
    (ms isa Vector && length(ms) == 1) || (println("== ", name, " | no single method"); return)
    mi = CC.specialize_method(ms[1])
    keep = CC.ClosedCheck(base)
    errors, parents = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], world, base; keep))
    cis = Base.IdSet{Core.CodeInstance}()
    for (k, v) in parents
        push!(cis, k); push!(cis, v[1])
    end
    if isdefined(mi, :cache)             # the entry, where it invokes nothing
        ci = mi.cache
        while true
            ci.owner === keep && push!(cis, ci)
            isdefined(ci, :next) || break
            ci = ci.next
        end
    end
    nsrc = 0; whole = Any[]; rest = Any[]
    for ci in cis
        inf = ci.inferred
        src = inf isa Core.CodeInfo ? inf : inf isa String ? (try Base._uncompressed_ir(ci, inf) catch; nothing end) : nothing
        src isa Core.CodeInfo || continue
        nsrc += 1
        m = CC.get_ci_mi(ci)
        spt = CC.sptypes_from_meth_instance(m)
        for (i, st) in enumerate(src.code)
            Meta.isexpr(st, :(=)) && (st = st.args[2])
            Meta.isexpr(st, :call) || continue
            fT = CC.argextype(st.args[1], src, spt)
            (fT isa Core.Const && fT.val === Core.throw_methoderror) || continue
            ts = Any[argT(a, src, spt, m) for a in st.args[2:end]]
            tt = try Tuple{ts...} catch; continue end
            got = try Base._methods_by_ftype(tt, -1, world) catch; nothing end
            n = got isa Vector ? length(got) : -1
            where_ = m.def isa Method ? string(Base.moduleroot(m.def.module), ": ", m.def.name) : "toplevel"
            entry = string(where_, "  raises for ", tt, "  [", n, " methods at these types]")
            push!(n == 0 ? whole : rest, entry)
        end
    end
    println("== ", name, " | refusals: ", count(x -> !x[1], errors), " | verifier warnings: ", count(x -> x[1], errors),
            " | instances read: ", nsrc, " of ", length(cis),
            " | throw_methoderror: ", length(whole) + length(rest), " (no method at the types known: ", length(whole),
            ", a split's rest: ", length(rest), ")")
    for e in unique(whole)[1:min(end, show)]; println("     WHOLE ", first(e, 260)); end
    for e in unique(rest)[1:min(end, show)]; println("     REST  ", first(e, 260)); end
    flush(stdout)
end
function argT(@nospecialize(a), src, spt, mi)
    if a isa Core.Argument && src.slottypes === nothing && mi.def isa Method
        ps = Any[(Base.unwrap_unionall(mi.specTypes)::DataType).parameters...]
        n = Int(mi.def.nargs)
        mi.def.isva && (ps = Any[ps[1:n-1]..., Tuple{ps[n:end]...}])
        return a.n <= length(ps) ? ps[a.n] : Any
    end
    return CC.widenconst(CC.argextype(a, src, spt))
end
function sites(name, f, argtypes)
    r = fully_typed(f, argtypes)
    println("== ", name, " | closed: ", isfullytyped(r), " | session: ", isfullytyped(r; session = true), " | session sites: ", length(r.session_sites))
    for s in r.session_sites[1:min(end, 4)]
        println("     SITE ", basename(string(s.file)), ":", s.line, "  ", first(s.call, 120), "  <- ", first(join(s.cause, " <- "), 200))
    end
    flush(stdout)
end
module OP
struct O1 end
unionidiom(x::Int) = (i = findfirst(==(x), [1, 2, 3]); i + 1)
strerr(x) = x + "a"
end
using .OP: O1
module OM
mutable struct M1 end          # a stand-in that is no singleton
same(x, y) = x === y ? 1 : 2
end
using .OM: M1
same(x, y) = x === y ? 1 : 2
for (n, T) in (("a singleton struct", O1), ("a mutable struct", M1))
    r = Base.infer_return_type(same, (T, T)); e = Base.infer_effects(same, (T, T))
    println("== x === y ? 1 : 2 at ", n, " | plain inference's result: ", r, " | constant: ", Base.return_types(same, (T, T)))
    ct = Base.code_typed(same, (T, T))[1]
    println("     ", replace(string(ct.first.code), "\n" => " "))
end
census("sum(::Vector{M}) at a mutable stand-in", sum, (Vector{M1},))
census("push!(::Vector{M}, ::M) at a mutable stand-in", push!, (Vector{M1}, M1))
census("control: findfirst(...) + 1", OP.unionidiom, (Int,))
census("control: Int + String", OP.strerr, (Int,))
census("sum(::Vector{O}): + has no method", sum, (Vector{O1},))
census("sort!(::Vector{O}): isless has no method", sort!, (Vector{O1},))
census("push!(::Vector{O}, ::O)", push!, (Vector{O1}, O1))
census("Dict{O, Int} setindex!", setindex!, (Dict{O1, Int}, Int, O1))
hello(args::Vector{String}) = (println(Core.stdout, "n = ", length(args)); 0)
census("hello: println(Core.stdout, …)", hello, (Vector{String},))
using TraitTables
using TraitTables.TableCore
base() = (t = TableCore.emptytable(); addcolumn!(t, "x", [0.5, 1.5]); addcolumn!(t, "s", ["a", "b"]); t)
mainA(args::Vector{String}) = (t = base(); length(TraitTables.summary_text(t)))
struct Cents <: Real; c::Int; end
mainJ(args::Vector{String}) = (t = base(); addcolumn!(t, "c", [Cents(1), Cents(2)]); length(TraitTables.summary_text(t)))
census("TraitTables A: the package's own column types", mainA, (Vector{String},); show = 12)
census("TraitTables J: a column of the program's own Real, no Float64 method", mainJ, (Vector{String},); show = 12)
println("done")
