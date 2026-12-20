# E-645: move 2's probe. The bounds check in its two forms (BoundsProbe.jl) on the sampled must-refuse rows, on
# `TableCore`'s entries, and on probe 3's harness, beside the present check on the same build.
#     julia --startup-file=no --project=<TraitWorld> probe.jl <must-refuse rows dir> <TableCore.jl> [rows|tablecore|cost]...
using TraitWorld, Printf
const TW = TraitWorld
include(joinpath(@__DIR__, "BoundsProbe.jl"))
using .BoundsProbe
const BP = BoundsProbe
const NARROW = get(ENV, "FTA2_NARROW", "") == "1"
NARROW && BP.install_narrowing!()
println("the fourth change (a refinement at a stand-in kept): ", NARROW ? "on" : "off")

const CORPUS = ARGS[1]
const TABLECORE = ARGS[2]
const PARTS = length(ARGS) > 2 ? ARGS[3:end] : ["rows", "tablecore", "cost"]
const LOCAL = joinpath(@__DIR__, "rows")
# one row per way a type is told apart (the design §5), and three rows that must pass
const SAMPLE = [("A1", "dispatch at a concrete type"), ("A3", "dispatch at Type{T}"), ("A5", "dispatch at an abstract family"),
                ("X6", "dispatch at a splat"), ("E", "a builtin: a field of the stand-in"),
                ("R1", "a folded branch: reflection, fieldcount(T)"), ("R2", "layout: isbitstype(T)"),
                ("X9", "reflection into a value: Val(isbitstype(T))"), ("H1", "a test by methods: applicable"),
                ("G1", "a generated function"), ("D1", "narrowing: isa, then a field (rule 10)"),
                ("B2", "an abstract bound: a helper's second method (rule 10)")]
const CONTROLS = ["P1", "P2", "N1"]
# (FTA2_ROWS=A1,R1 runs those rows only)
const ONLY = haskey(ENV, "FTA2_ROWS") ? split(ENV["FTA2_ROWS"], ",") : nothing

firstline(s) = replace(first(split(string(s), '\n')), r"\s+" => " ")
function loadrow(id)
    for dir in (LOCAL, CORPUS), f in readdir(dir)
        endswith(f, ".jl") || continue
        r = Base.include(Module(), joinpath(dir, f))
        r.id == id && return r
    end
    error("no row $id")
end
# the modules a row's package checks (those in a fully typed mode), defined without the present check at their end
function define_unchecked(src::String, keep::Bool)
    checked = String[]
    for m in eachmatch(r"module (\w+)\n(.*?)\nend\n"s, src)
        occursin("@enforce_fully_typed", m.captures[2]) && push!(checked, m.captures[1])
    end
    include_string(Main, keep ? src : replace(src, "@enforce_fully_typed " => ""))
    return Module[Base.invokelatest(getglobal, Main, Symbol(n)) for n in checked]
end
fmt(fs) = isempty(fs) ? "-" : join((string(f.kind, ": ", first(f.what, 110)) for f in fs[1:min(2, end)]), " | ")

function present(ms, root; walk = true)
    cs = TW._check_methods(ms; root, walk)
    return [(c.method, TW.isfullytyped(c), isempty(c.faults) ? (c.sig === nothing ? c.notes : String[]) : [string(f.kind, ": ", f.what) for f in c.faults]) for c in cs]
end

if "rows" in PARTS
    println("=== rows (", length(SAMPLE), " sampled, ", length(CONTROLS), " controls that must pass)")
    nref = Dict(:A => 0, :B => 0, :nowalk => 0, :walk => 0)
    function onerow(id, way)
        r = loadrow(id)
        mods = try define_unchecked(r.package, r.expect === :pass) catch e; println(id, ": the package does not define: ", firstline(sprint(showerror, e))); return end
        haskey(r, :after) && try include_string(Main, r.after) catch end
        line = Any[rpad(id, 4), rpad(way, 46), " must ", rpad(string(r.expect), 7)]
        for form in (:A, :B)
            fs = Any[]; un = Any[]
            t = @elapsed for M in mods
                ms = TW.package_entries(M)
                vs, st = BP.check_entries(ms, form; root = TW._package_root(M))
                for v in vs; append!(fs, BP.faults(v)); end
            end
            refused = !isempty(fs)
            ok = (r.expect === :pass) != refused
            r.expect === :pass || (nref[form] += refused)
            push!(line, string(" ", form, ": ", ok ? "PASS" : "FAIL", refused ? " refused" : " defines", @sprintf(" (%.2f s)", t)))
            println("  ", id, " ", form, " faults: ", fmt(fs))
        end
        for walk in (false, true)
            pfs = Any[]
            for M in mods
                for (m, ok, why) in present(TW.package_entries(M), TW._package_root(M); walk)
                    ok || push!(pfs, string(m.name, ": ", isempty(why) ? "not fully typed" : first(why[1], 110)))
                end
            end
            r.expect === :pass || (nref[walk ? :walk : :nowalk] += !isempty(pfs))
            push!(line, string(walk ? "; with" : "  present's entries without", " the walk: ", isempty(pfs) ? "pass" : "refused"))
            isempty(pfs) || println("  ", id, " present (walk ", walk, ") faults: ", first(pfs[1], 160))
        end
        println(join(line))
    end
    for (id, way) in vcat(SAMPLE, [(c, "control: must pass") for c in CONTROLS])
        ONLY === nothing || id in ONLY || continue
        Base.invokelatest(onerow, id, way)
    end
    println("rows refused: A ", nref[:A], " of ", length(SAMPLE), ", B ", nref[:B], " of ", length(SAMPLE),
            "; the present check's entries without the walk ", nref[:nowalk], ", with it ", nref[:walk], " of ", length(SAMPLE),
            " (rule 10 at the module's end and the program's check not counted there: the corpus runner's log)")
end

if "diag" in PARTS
    # Form B's lookup: does Julia's lookup in the could-join mode keep a method at a type that could join a fresh trait?
    Core.eval(Main, :(module BD; using TraitWorld; @trait_module; @trait SBd; hh(x) = 1; hh(x::Int) = 2; kk(::Type{T}) where {T} = 1;
                      kk(::Type{Int}) = 2; vv(::Vector{T}) where {T} = 1; vv(::Vector{Int}) = 2; end))
    function diag()
        B = getglobal(Main, :BD); SBd = B.SBd
        w = Base.get_world_counter()
        cj(a, b) = ccall(:jl_could_join, Cint, (Any, Any), a, b)
        names(ms) = ms isa Vector ? [string(m.method.sig) for m in ms] : ms
        println("could_join(Int, SBd) = ", cj(Int, SBd), "; typeintersect(SBd, Int): normal ", typeintersect(SBd, Int),
                ", could ", BP.could(() -> typeintersect(SBd, Int), true))
        for (f, a) in ((B.hh, SBd), (B.kk, Type{SBd}), (B.vv, Vector{SBd}))
            sig = Tuple{typeof(f), a}
            println(sig, ": normal ", names(Base._methods_by_ftype(sig, nothing, 10, w)), "; could ",
                    names(BP.could(() -> Base._methods_by_ftype(sig, nothing, 10, w), true)))
        end
    end
    Base.invokelatest(diag)
end

if "tablecore" in PARTS
    println("=== TableCore")
    include(TABLECORE)
    TC = getglobal(Main, :TableCore)
    println("the owner of nrows: ", typeof(TC.nrows).name.module, ", parentmodule ", parentmodule(TC.nrows))
    ms = TW.package_entries(TC)
    tp = @elapsed pr = present(ms, TC)
    tpn = @elapsed prn = present(ms, TC; walk = false)
    res = Dict{Symbol,Any}()
    tim = Dict{Symbol,Float64}()
    for form in (:A, :B)
        tim[form] = @elapsed (res[form] = BP.check_entries(ms, form; root = TC))
    end
    cnt = Dict(k => 0 for k in (:present, :nowalk, :A, :B, :keptA, :keptB, :newA, :newB))
    for (i, m) in enumerate(ms)
        p = pr[i][2]; pn = prn[i][2]
        a = BP.passes(res[:A][1][i]); b = BP.passes(res[:B][1][i])
        cnt[:present] += p; cnt[:nowalk] += pn; cnt[:A] += a; cnt[:B] += b
        p && a && (cnt[:keptA] += 1); p && b && (cnt[:keptB] += 1)
        !p && a && (cnt[:newA] += 1); !p && b && (cnt[:newB] += 1)
        sig = res[:A][1][i].sig
        println(rpad(string(m.name, "(", join(string.(Base.unwrap_unionall(m.sig).parameters[2:end]), ", "), ")"), 70), " present ", p ? "pass" : "FAIL",
                "  nowalk ", pn ? "pass" : "FAIL", "  A ", a ? "pass" : "FAIL", "  B ", b ? "pass" : "FAIL")
        p || println("    present: ", first(string(isempty(pr[i][3]) ? "" : pr[i][3][1]), 200))
        a || println("    A: ", fmt(BP.faults(res[:A][1][i])))
        b || println("    B: ", fmt(BP.faults(res[:B][1][i])))
    end
    println(@sprintf("TableCore: %d entries; pass: present %d, present without the walk %d, A %d, B %d; kept of the present's passes: A %d, B %d; passes the present refuses: A %d, B %d",
                     length(ms), cnt[:present], cnt[:nowalk], cnt[:A], cnt[:B], cnt[:keptA], cnt[:keptB], cnt[:newA], cnt[:newB]))
    println(@sprintf("TableCore check time (first, in this process): present %.2f s, present without the walk %.2f s, A %.2f s, B %.2f s",
                     tp, tpn, tim[:A], tim[:B]))
    for form in (:A, :B)
        st = res[form][2]
        println("TableCore ", form, ": lookups at an open value ", st.lookups, ", generalized ", st.generalized, ", narrowed ", st.narrowed,
                ", notes ", length(st.notes), " (listed ", count(n -> !n.own || n.kind === :residual, st.notes), ")")
    end
end

if "cost" in PARTS
    println("=== cost: probe 3's harness")
    triv(i) = "function f$i(v::Vector{T}, i::Int)::T where {T}; x = v[i]; v[i] = x; return x; end"
    typi(i) = """function g$i(v::Vector{T}, x::T)::Int where {T}
        n = 0
        for y in v
            isequal(y, x) && (n += 1)
        end
        push!(v, x)
        return n + length(v)
    end"""
    function mk(name, K, gen, pre)
        src = string("module ", name, "\nusing TraitWorld\n@trait_module\nexport ", join((string(pre, i) for i in 1:K), ", "), "\n",
                     join((gen(i) for i in 1:K), "\n"), "\nend\n")
        return include_string(Main, src)
    end
    function plain(M, K, pre, tt)
        return @elapsed for i in 1:K
            f = Base.invokelatest(getglobal, M, Symbol(pre, i))
            Base.invokelatest(Base.return_types, f, tt)
        end
    end
    OWNER = Dict(:A => Ref(:probeA), :B => Ref(:probeB))
    probe(M, form) = (t = @elapsed ((vs, st) = BP.check_entries(TW.package_entries(M; own = true), form; root = M, owner = OWNER[form]));
                      println(@sprintf("    %s %s: the pass %.1f ms, the check signatures %.1f ms, lookups at an open value %d, generalized %d",
                                       form, nameof(M), 1000st.tinf, 1000st.tsig, st.lookups, st.generalized));
                      (t, count(BP.passes, vs), length(vs)))
    presentcheck(M) = (t = @elapsed (r = Base.invokelatest(TW.check_fully_typed, M; own = true)); (t, TW.isfullytyped(r)))
    for (nm, gen, pre) in ((:W0a, triv, "f"), (:W0b, typi, "g"))
        M = mk(nm, 4, gen, pre); presentcheck(M); plain(M, 4, pre, (Vector{Int}, Int))
        probe(mk(Symbol(nm, :A), 4, gen, pre), :A); probe(mk(Symbol(nm, :B), 4, gen, pre), :B)
    end
    for (label, gen, pre, tt) in (("trivial", triv, "f", (Vector{Float64}, Int)), ("typical", typi, "g", (Vector{Float64}, Float64)))
        for K in (10, 40)
            tp = plain(mk(Symbol("P", pre, K), K, gen, pre), K, pre, tt)
            tc, ok = presentcheck(mk(Symbol("M", pre, K), K, gen, pre))
            out = Any[]
            for form in (:A, :B)
                t1, n1, _ = probe(mk(Symbol("Q", form, pre, K), K, gen, pre), form)
                t2, n2, _ = probe(mk(Symbol("R", form, pre, K), K, gen, pre), form)
                push!(out, @sprintf("%s %.1f ms (%.3f ms/entry, ratio %.1f), again %.1f ms (%.3f ms/entry, ratio %.1f), pass %d of %d",
                                    form, 1000t1, 1000t1 / K, t1 / tp, 1000t2, 1000t2 / K, t2 / tp, n2, K))
            end
            println(@sprintf("%s K=%d: plain inference %.2f ms (%.4f ms/entry); present check %.1f ms (%.2f ms/entry, ratio %.1f, fully typed %s); ",
                             label, K, 1000tp, 1000tp / K, 1000tc, 1000tc / K, tc / tp, ok), join(out, "; "))
        end
    end
end
