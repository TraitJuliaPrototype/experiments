# ne6: ../ne5/cores.jl with the frames read past the edges and the entry's predicate's undecided answers per core.
# ne5: ../ne2/cores.jl with the tripwire's count per core. The bounds check (TraitWorld `check_bounds`, move 2's second stage) on probe 3's harness, `TableCore` and `ODECore`:
# each entry's verdict, and the cost against plain inference of the same methods.
#     julia --project=env cores.jl <TableCore.jl> [cost] [tablecore] [odecore]
using TraitWorld, Printf
const TW = TraitWorld
const B = TraitWorld.Bounds
const CC = Base.Compiler
const PARTS = ARGS[2:end]
using Profile

fmt(f) = string(f.kind, ": ", first(string(f.what), 150), " (", basename(string(f.file)), ":", f.line, ")")
function show_report(r; label)
    n = Dict(:pass => 0, :refused => 0, :notyet => 0)
    nob = 0; nres = 0; kinds = Dict{Symbol,Int}()
    for v in r.verdicts
        n[v.verdict] += 1; nob += length(v.obligations); nres += length(v.residuals)
        for f in v.faults; kinds[f.kind] = get(kinds, f.kind, 0) + 1; end
        sig = v.sig === nothing ? "" : join(string.(Base.unwrap_unionall(v.sig).parameters[2:end]), ", ")
        println(rpad(string(v.method.name, "(", first(sig, 90), ")"), 100), " ", v.verdict, "  obligations ", length(v.obligations),
                ", residuals ", length(v.residuals), ", calls ", length(v.record))
        for f in v.faults[1:min(3, end)]
            println("    ", fmt(f))
        end
    end
    println(@sprintf("%s: %d methods (entries and barriers' callees): pass %d, refused %d, not yet %d; obligations %d, residuals %d; faults by kind %s; %.2f s",
                     label, length(r.verdicts), n[:pass], n[:refused], n[:notyet], nob, nres, string(kinds), r.seconds))
end
# plain inference of the same methods, warm: each entry at its check signature with every stand-in under `Any` put at `Float64`
# (an entry whose stand-ins have another bound is left out), in Julia's own interpreter, the session's cache
function plain_of(ms)
    world = Base.get_world_counter()
    mis = Any[]
    for m in ms
        cs = TW._served_check_signature(m, TW.check_signature(m))
        cs.sig === nothing && continue
        ok = true
        sub(T, d = 0) = d > 10 ? T : T isa DataType && TW.is_standin(T) ? (T.name === (TW.Opaque.body::DataType).name ? Float64 : (ok = false; T)) :
            T isa DataType && !isempty(T.parameters) ? (try T.name.wrapper{Any[sub(p, d + 1) for p in T.parameters]...} catch; ok = false; T end) : T
        s = sub(cs.sig)
        ok || continue
        env = ccall(:jl_type_intersection_with_env, Any, (Any, Any), s, m.sig)::Core.SimpleVector
        env[1] === Union{} && continue
        push!(mis, CC.specialize_method(m, s, env[2]::Core.SimpleVector))
    end
    # warm: each entry inferred once (its callees then in Julia's cache), then each entry's own frame inferred again,
    # inference only, as the bounds check infers each entry's frames afresh
    for mi in mis
        CC.typeinf_type(CC.NativeInterpreter(world), mi)
    end
    t = @elapsed for mi in mis
        CC.typeinf_frame(CC.NativeInterpreter(world), mi, false)
    end
    return t, length(mis)
end
function core(M; label)
    ms = TW.package_entries(M)
    tp, np = plain_of(ms)
    r1 = check_bounds(M)
    B.reset!()
    t2 = @elapsed (r2 = check_bounds(M))
    t3 = @elapsed check_bounds(M)
    B.reset!()
    t4 = @elapsed check_bounds(M; ms)
    show_report(r2; label)
    # (ne5) the tripwire over the four checks of this core: every statement at a stand-in typed by a rule of the engine
    fr, ns, nh = B.tripwire()
    println(label, " tripwire: ", fr, " frames, ", ns, " statements at a stand-in, ", nh, " hits")
    for h in B.TRIP
        println("  tripwire hit: ", h[1] isa Method ? string(h[1].module, ".", h[1].name) : h[1], " statement ", h[2], " ", h[3], " (mark ", h[4], "): ", h[5])
    end
    B.tripwire_reset!()
    println(label, " past the edges: ", B.UNREACHED[], " frames with faults; undecided: ", B.UNDECIDED_N[], " answers")
    B.UNREACHED[] = 0; B.UNDECIDED_N[] = 0
    nent = length(ms)
    println(@sprintf("%s cost: %d entries; plain inference of %d of them at Float64 %.1f ms (%.3f ms/entry); the bounds check first %.1f ms, warm %.1f ms (%.2f ms/entry, ratio %.1f), the pass alone (entries given) %.1f ms (%.2f ms/entry, ratio %.1f), from the verdict cache %.2f ms",
                     label, nent, np, 1000tp, 1000tp / max(np, 1), 1000r1.seconds, 1000t2, 1000t2 / nent, (t2 / nent) / (tp / max(np, 1)), 1000t4, 1000t4 / nent, (t4 / nent) / (tp / max(np, 1)), 1000t3))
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
    mk(name, K, gen, pre) = include_string(Main, string("module ", name, "\nusing TraitWorld\n@trait_module\nexport ",
        join((string(pre, i) for i in 1:K), ", "), "\n", join((gen(i) for i in 1:K), "\n"), "\nend\n"))
    plain(M, K, pre, tt) = @elapsed for i in 1:K
        Base.invokelatest(Base.return_types, Base.invokelatest(getglobal, M, Symbol(pre, i)), tt)
    end
    bounds(M) = (t = @elapsed (r = Base.invokelatest(check_bounds, M)); (t, r))
    # the pass alone: the entries found first (untimed), as plain inference is given its functions
    function pass_only(M)
        ms = Base.invokelatest(TW.package_entries, M)
        t = @elapsed (r = Base.invokelatest(check_bounds, M; ms))
        return t, r
    end
    for (nm, gen, pre) in ((:W0a, triv, "f"), (:W0b, typi, "g"))
        M = mk(nm, 4, gen, pre); bounds(M); plain(M, 4, pre, (Vector{Int}, Int))
    end
    for (label, gen, pre, tt) in (("trivial", triv, "f", (Vector{Float64}, Int)), ("typical", typi, "g", (Vector{Float64}, Float64)))
        for K in (10, 40)
            tp = plain(mk(Symbol("P", pre, K), K, gen, pre), K, pre, tt)
            t1, r1 = bounds(mk(Symbol("Q", pre, K), K, gen, pre))
            t2, r2 = bounds(mk(Symbol("R", pre, K), K, gen, pre))
            t4, _ = pass_only(mk(Symbol("S", pre, K), K, gen, pre))
            np = count(v -> v.verdict === :pass, r2.verdicts)
            println(@sprintf("%s K=%d: plain inference %.2f ms (%.4f ms/entry); bounds check %.1f ms (%.3f ms/entry, ratio %.1f), again %.1f ms (%.3f ms/entry, ratio %.1f); the pass alone (entries given) %.1f ms (%.3f ms/entry, ratio %.1f); pass %d of %d",
                             label, K, 1000tp, 1000tp / K, 1000t1, 1000t1 / K, t1 / tp, 1000t2, 1000t2 / K, t2 / tp, 1000t4, 1000t4 / K, t4 / tp, np, length(r2.verdicts)))
            label == "typical" && K == 10 && for f in r2.verdicts[1].faults; println("    ", fmt(f)); end
        end
    end
end
if "profile" in PARTS
    # where the warm check's time goes: probe 3's typical entries, K = 40, sampled
    mkp(name) = include_string(Main, string("module ", name, "\nusing TraitWorld\n@trait_module\nexport ", join(("g$i" for i in 1:40), ", "), "\n",
        join(("function g$i(v::Vector{T}, x::T)::Int where {T}\n n = 0\n for y in v\n isequal(y, x) && (n += 1)\n end\n push!(v, x)\n return n + length(v)\nend" for i in 1:40), "\n"), "\nend\n"))
    # (ten modules of 40 entries each, each checked once, after one to warm the engine: about 2,000 samples)
    Base.invokelatest(check_bounds, mkp(:PW))
    Ms = [mkp(Symbol("PX", i)) for i in 1:10]
    Profile.init(n = 10^7, delay = 0.0005)
    Profile.@profile for M in Ms; Base.invokelatest(check_bounds, M); end
    Profile.print(IOContext(stdout, :displaysize => (200, 220)); format = :flat, sortedby = :count, mincount = 20, noisefloor = 2)
    println("=== profile tree")
    Profile.print(IOContext(stdout, :displaysize => (400, 260)); format = :tree, maxdepth = 60, mincount = 40, noisefloor = 2)
end
if "profile1" in PARTS
    # what a check costs that does not grow with its entries: forty modules of one trivial entry each, the entries given
    mk1(name) = include_string(Main, string("module ", name, "\nusing TraitWorld\n@trait_module\nexport f1\n",
        "function f1(v::Vector{T}, i::Int)::T where {T}; x = v[i]; v[i] = x; return x; end\nend\n"))
    Base.invokelatest(check_bounds, mk1(:PY0))
    Ms = [mk1(Symbol("PY", i)) for i in 1:40]
    es = [Base.invokelatest(TW.package_entries, M) for M in Ms]
    Profile.clear()
    t = @elapsed Profile.@profile for (M, ms) in zip(Ms, es); Base.invokelatest(check_bounds, M; ms); end
    println(@sprintf("=== profile1: 40 modules of one entry, the pass alone: %.1f ms per module", 1000t / 40))
    Profile.print(IOContext(stdout, :displaysize => (200, 220)); format = :flat, sortedby = :count, mincount = 10, noisefloor = 2)
end
if "tablecore" in PARTS
    println("=== TableCore")
    include(ARGS[1])
    Base.invokelatest(core, getglobal(Main, :TableCore); label = "TableCore")
end
if "odecore" in PARTS
    println("=== ODECore")
    @eval using ODECore
    Base.invokelatest(core, getglobal(Main, :ODECore); label = "ODECore")
end
if "odeprof" in PARTS
    # where ODECore's warm check goes: the pass alone (entries given), the verdict cache emptied, sampled
    @eval using ODECore
    M = getglobal(Main, :ODECore)
    ms = Base.invokelatest(TW.package_entries, M)
    # (the state of `core`'s warm run: plain inference of the entries first, the check once, the verdict cache emptied)
    Base.invokelatest(plain_of, ms)
    Base.invokelatest(check_bounds, M; ms)
    B.reset!()
    t0 = @elapsed Base.invokelatest(check_bounds, M; ms)
    B.reset!()
    println(@sprintf("=== odeprof: the pass alone, warm, unprofiled: %.1f ms", 1000t0))
    Profile.clear(); Profile.init(n = 10^7, delay = 0.001)
    t = @elapsed Profile.@profile Base.invokelatest(check_bounds, M; ms)
    println(@sprintf("=== odeprof: ODECore's pass alone, warm, %.1f ms; frames of the check's owner: %d", 1000t,
                     sum(m -> (n = 0; for s in Base.specializations(m); c = isdefined(s, :cache) ? s.cache : nothing
                         while c !== nothing; c.owner isa Base.RefValue && (n += 1); c = isdefined(c, :next) ? c.next : nothing; end; end; n),
                         [x for x in Base.invokelatest(TW._package_methods, M) .|> first]; init = 0)))
    Profile.print(IOContext(stdout, :displaysize => (200, 220)); format = :flat, sortedby = :count, mincount = 25, noisefloor = 2)
end
