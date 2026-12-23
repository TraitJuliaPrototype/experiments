# E-921: the present closed build's instances and members (its check, run in a session: `closed_check`'s own steps)
# against one pass: each instance inferred once, no split at a set; a worklist over the types that reach each open call.
using TraitWorld
const TW = TraitWorld; const CC = Base.Compiler
TW._build_base()
const FROZEN = Ref(false)
const RTS = IdDict{Any,Any}()        # the one pass: each inferred instance's result type
# --- two of the compiler's functions with a switch: the members a split reads (none, in the one pass), and the place of an
# open call's result (a site of its own, as a callee's result has)
let src = readlines(joinpath(dirname(Sys.BINDIR), "..", "Compiler", "src", "typeinfer.jl"))
    i = findfirst(startswith("function closed_origins!"), src); j = findnext(==("end"), src, i)
    t = join(src[i:j], "\n")
    a = "        elseif isexpr(stmt, :call) && length(stmt.args) >= 3\n            f = singleton"
    @assert occursin(a, t)
    t = replace(t, a => "        elseif B5F[] && b5_open(stmt, src, sptypes, argts)\n            push!(out, closed_site(mi, 10000 + x.id, T))\n" * a)
    # (a callee's result has the callee's place, whatever the caller's assertion knows of it: `Core._callable_result(x, S)::S`)
    a2 = "push!(out, cmi isa MethodInstance ? closed_site(cmi, 0, edge isa CodeInstance ? widenconst(edge.rettype) : T) : T)"
    @assert occursin(a2, t)
    t = replace(t, a2 => "B5F[] && cmi isa MethodInstance && haskey(B5RT, cmi) ? push!(out, closed_site(cmi, 0, B5RT[cmi])) : " * a2)
    Core.eval(CC, :(const B5F = $FROZEN)); Core.eval(CC, :(const B5RT = $RTS))
    Core.eval(CC, :(b5_open(s, src, sptypes, argts) = isexpr(s, :call) && !(widenconst(argextype(s.args[1], src, sptypes, argts)) <: Core.Builtin)))
    Core.eval(CC, Meta.parse(t))
    s2 = readlines(joinpath(dirname(Sys.BINDIR), "..", "Compiler", "src", "abstractinterpretation.jl"))
    i = findfirst(startswith("function closed_candidates(@nospecialize(p))"), s2); j = findnext(==("end"), s2, i)
    t = join(s2[i:j], "\n")
    Core.eval(CC, Meta.parse(replace(t, "p))\n" => "p))\n    B5F[] && return nothing\n"; count = 1)))
    # B5_OPEN=1: a call at a type that hides a member's form (a record's family, a wrapper's, or a value of no known type in code
    # that is not Julia's) is not inferred at that type: it is left open, as a session leaves it, for the count to answer
    if get(ENV, "B5_OPEN", "0") == "1"
        Core.eval(CC, quote
            const B5N = Dict{Symbol,Int}()
            b5_leave(@nospecialize(a)) = (isvarargtype(a) && return false; T = widenconst(a); (closed_keeps_type(T) || has_free_typevars(T) || isType(T)) && return false;
                T isa Union ? (b5_leave(T.a) || b5_leave(T.b)) : (closed_wrapper_set(T) !== nothing || closed_record_family(T)))
            b5_julia(sv) = (mi = frame_instance(sv); m = mi isa MethodInstance && mi.def isa Method ? mi.def.module : Core; r = Base.moduleroot(m); r === Base || r === Core)
            b5_any(@nospecialize(a)) = !isvarargtype(a) && widenconst(a) === Any
        end)
        i = findfirst(startswith("function abstract_call_gf_by_type(interp::AbstractInterpreter"), s2); j = findnext(==("end"), s2, i)
        b = findnext(l -> occursin("closed_bound = nothing))", l), s2, i)     # the end of the signature
        t = join([s2[i:b]; "    if B5F[] && (any(b5_leave, arginfo.argtypes) || (!b5_julia(sv) && any(b5_any, arginfo.argtypes)))";
            "        D = declared_result_type_at_call(interp, func, atype)"; "        return Future(CallMeta(D, Any, Effects(), NoCallInfo()))"; "    end"; s2[b+1:j]], "\n")
        Core.eval(CC, :(declared_result_type_at_call(interp, @nospecialize(f), @nospecialize(at)) = Any))
        Core.eval(CC, Meta.parse(t))
    end
    # (nor the session's split over a set's first four members)
    i = findfirst(startswith("function operation_split_type("), s2); j = findnext(==("end"), s2, i)
    t = join(s2[i:j], "\n"); a = "    tt = unwrap_unionall(atype)::DataType\n"; @assert occursin(a, t)
    Core.eval(CC, Meta.parse(replace(t, a => "    B5F[] && return nothing\n" * a; count = 1)))
end
const BASE = TW._build_base()

function with_check(f, owner, world)
    mq = ccall(:jl_set_membership_query_world, UInt, (UInt,), world); act = CC.CLOSED_ACTIVE[]
    CC.CLOSED_ACTIVE[] = owner
    empty!(CC.closed_tables().operation_instances); CC.closed_used_reset!()
    try TW._with_build_settings(f) finally
        CC.CLOSED_ACTIVE[] = act; ccall(:jl_set_membership_query_world, UInt, (UInt,), mq)
    end
end
params() = CC.InferenceParams(; force_enable_inference = true)
errors_of(cis, owner, world) = count(e -> !e.first && !(e.second isa CC.TrimVerifier.DeclaredWider) && !(e.second isa CC.TrimVerifier.NoMethod),
    Core._call_in_world(owner.mode.verify_world, CC.TrimVerifier.get_verify_typeinf_trim, cis, owner, world)[1])

# the present build's rounds, as `closed_check` runs them, its last round's code kept
function present(mis, world)
    owner = CC.ClosedCheck(BASE); infos = Any[]; rounds = 0; perround = Int[]
    r = with_check(owner, world) do
        t = @elapsed while true
            empty!(CC.closed_tables().candidate_counts); empty!(owner.below)
            infos = Any[]
            interp = CC.NativeInterpreter(world; inf_params = params(), closed = owner)
            lq = CC.CompilationQueue(; interp); wq = CC.CompilationQueue(; interp); append!(wq, mis)
            n0 = length(owner.codes)
            CC.compile!(infos, wq; invokelatest_queue = lq, external_linkage = false)
            CC.compile!(infos, lq; invokelatest_queue = lq, external_linkage = false)
            push!(perround, length(owner.codes) - n0)
            union!(owner.opinsts, CC.closed_tables().operation_instances)
            CC.closed_note_used!(infos); ccall(:jl_member_queue_drain, Cint, ())
            (rounds < 16 && CC.closed_candidates_grew()) || CC.closed_no_member_round(rounds) || break
            rounds += 1
            union!(CC.closed_tables().operation_instances, owner.opinsts)
            stale = Base.IdSet{Any}(); CC.closed_build_reinfer!(world, stale, owner); CC.closed_invalidate_callers!(infos, stale, world, owner)
        end
        M = Dict{Any,Any}(X => Any[C for C in something(CC.closed_candidates(X), Any[]) if C <: X] for X in keys(CC.closed_tables().candidate_counts))
        (; M, errors = errors_of(infos, owner, world), t)
    end
    return (; r..., infos, rounds = rounds + 1, perround, owner)
end

struct Site; mi; src; idx::Int; step::Int; end
const STEP = Ref(0)
# members that are type values (a trait of types, CSV's `CellType`): the present build reads them from the memberships, not from a flow
const TYPEVALS = IdDict{Any,Vector{Any}}()
function type_members(T)
    get!(TYPEVALS, T) do
        fr = FROZEN[]; FROZEN[] = false
        try Any[C for C in something(CC.closed_candidates(T), Any[]) if C <: Type && !CC.has_free_typevars(C)] finally FROZEN[] = fr end
    end
end
const SPECIAL = Any[Core._apply_iterate, Core.invokelatest, Core._call_latest, Core.invoke_in_world, Core.invoke, Core.finalizer, Core.modifyfield!, Core._call_in_world]
function argts_of(mi, src)
    src.slottypes isa Vector{Any} && return src.slottypes
    a = Any[CC.isvarargtype(p) ? Any : p for p in Base.unwrap_unionall(mi.specTypes).parameters]; while length(a) < 64; push!(a, Any); end; a
end
function collect_sites!(sites, special, infos, from)
    mi = nothing
    for k in from:length(infos)
        it = infos[k]
        it isa Core.CodeInstance && (mi = CC.get_ci_mi(it))
        (it isa Core.CodeInfo && mi isa Core.MethodInstance && it.ssavaluetypes isa Vector{Any}) || continue
        spt = CC.sptypes_from_meth_instance(mi); at = argts_of(mi, it)
        for i in eachindex(it.code)
            s = it.code[i]; Meta.isexpr(s, :(=)) && (s = s.args[2])
            Meta.isexpr(s, :call) || continue
            ft = CC.widenconst(CC.argextype(s.args[1], it, spt, at))
            if ft <: Core.Builtin
                f = CC.singleton_type(ft); ft === Core.IntrinsicFunction || (f === nothing || any(x -> x === f, SPECIAL)) && push!(special, Site(mi, it, i, STEP[]))
            else push!(sites, Site(mi, it, i, STEP[])) end
        end
    end
end
# the types that reach the value `x`, by the flows (`:use`), or every type made that fits (`:made`)
function reach(x, s::Site, spt, at, made)
    T = CC.widenconst(CC.argextype(x, s.src, spt, at)); out = Base.IdSet{Any}()
    addc(t) = t isa Union ? (addc(t.a); addc(t.b)) : push!(out, t)
    CC.closed_keeps_type(T) && (addc(T); return out)
    CC.isType(T) && !CC.has_free_typevars(T) && (push!(out, T); return out)
    if made !== nothing
        for t in made; t <: T && push!(out, t); end; return out
    end
    R = Base.IdSet{Any}(); work = Any[]
    for o in CC.closed_origins!(Any[], x, s.src, spt, at, s.mi, BitSet())
        function seed(o)
            o isa Union && return (seed(o.a); seed(o.b))
            o isa DataType && isconcretetype(o) && (o <: T && push!(out, o); return)
            o isa CC.ClosedSite || (o = CC.closed_place(o))
            CC.closed_set_place(o isa CC.ClosedSite ? Any : o) && for Q in CC.closed_reaching_places(o); Q in R || (push!(R, Q); push!(work, Q)); end
            o in R || (push!(R, o); push!(work, o))
        end
        seed(o)
    end
    while !isempty(work)
        for q in get(CC.closed_tables().flows, pop!(work), ()); q in R || (push!(R, q); push!(work, q)); end
    end
    for t in CC.closed_tables().used_types; t <: T && CC.closed_reaches(t, R) && push!(out, t); end
    T isa Union || T === Any || (for C in type_members(T); push!(out, C); end)
    return out
end
function made_types(infos)
    S = Base.IdSet{Any}()
    for it in infos; it isa Core.CodeInfo && it.ssavaluetypes isa Vector{Any} || continue
        for t in it.ssavaluetypes; u = CC.widenconst(t); u isa DataType && isconcretetype(u) && push!(S, u); end
    end
    for t in CC.closed_tables().used_types; push!(S, t); end
    S
end
function onepass(mis, world; mode = :use, bound = 4096)
    owner = CC.ClosedCheck(BASE); infos = Any[]; steps = 0
    FROZEN[] = true; empty!(RTS)
    try with_check(owner, world) do
        interp = CC.NativeInterpreter(world; inf_params = params(), closed = owner)
        lq = CC.CompilationQueue(; interp); wq = CC.CompilationQueue(; interp)
        sites = Site[]; special = Site[]; new = copy(mis); seenmi = Base.IdSet{Any}(); foreach(m -> push!(seenmi, m), mis)
        answers = IdDict{Any,Any}(); done = Set{Any}(); from = 1; tinf = 0.0; tflow = 0.0
        while true
            steps += 1; STEP[] = steps; get(ENV, "B5V", "0") == "1" && println("step ", steps, ": ", length(new), " new instances, ", length(sites), " open calls")
            tinf += @elapsed begin
                append!(wq, new); empty!(new)
                CC.compile!(infos, wq; invokelatest_queue = lq, external_linkage = false)
                CC.compile!(infos, lq; invokelatest_queue = lq, external_linkage = false)
            end
            tflow += @elapsed begin
            collect_sites!(sites, special, infos, from); from = length(infos) + 1
            np = CC.closed_tables().used_pairs
            rts = RTS; for it in infos; it isa Core.CodeInstance && (rts[CC.get_ci_mi(it)] = CC.widenconst(it.rettype)); end
            CC.closed_note_used!(infos)
            made = mode === :made ? made_types(infos) : nothing
            for s in sites
                st = s.src.code[s.idx]; Meta.isexpr(st, :(=)) && (st = st.args[2])
                spt = CC.sptypes_from_meth_instance(s.mi); at = argts_of(s.mi, s.src)
                cs = Any[collect(reach(a, s, spt, at, made)) for a in st.args]
                n = prod(big.(length.(cs)))
                if n == 0 || n > bound
                    answers[s] = (n == 0 ? :none : :many, findfirst(isempty, cs), Int(min(n, 10^9)), 0, length.(cs)); continue
                end
                T = CC.widenconst(s.src.ssavaluetypes[s.idx]); R = CC.closed_site(s.mi, 10000 + s.idx, T); hit = 0
                for c in Iterators.product(cs...)
                    sig = Tuple{c...}
                    ms = Base._methods_by_ftype(sig, 1, world); (ms isa Vector && length(ms) == 1) || continue
                    hit += 1; tm = CC.specialize_method(ms[1]::Core.MethodMatch)
                    tm in seenmi || (push!(seenmi, tm); push!(new, tm))
                    ps = Base.unwrap_unionall(tm.specTypes).parameters
                    for k in 1:min(length(ps), length(c))
                        P = ps[k]; CC.isvarargtype(P) && break
                        CC.closed_keeps_type(P) || CC.note_used_type!(c[k], CC.closed_site(tm, k, P))
                    end
                    if haskey(rts, tm) && !CC.closed_keeps_type(T)
                        rt = rts[tm]; rt === Union{} || (CC.closed_keeps_type(rt) ? CC.note_used_type!(rt, R) : CC.note_closed_flow!(CC.closed_site(tm, 0, rt), R))
                    end
                end
                answers[s] = (hit == 0 ? :nomethod : :ok, 0, Int(n), hit)
            end
            end
            (isempty(new) && CC.closed_tables().used_pairs == np) && break
            steps > 40 && (println("STOPPED at 40 steps"); break)
        end
        FROZEN[] = false; CC.closed_memo_reset!()
        members(X) = Any[C for C in something(CC.closed_candidates(X), Any[]) if C <: X]
        M = IdDict{Any,Any}(); for X in ASK; M[X] = members(X); end
        made = made_types(infos); MM = IdDict{Any,Any}(); for X in ASK; MM[X] = Any[t for t in made if t <: X]; end
        (; infos, sites, special, answers, steps, tinf, tflow, M, MM, owner)
    end finally FROZEN[] = false end
end
const ASK = Any[]
mis_of(infos) = (S = Base.IdSet{Any}(); for it in infos; it isa Core.CodeInstance && push!(S, CC.get_ci_mi(it)); end; S)
modof(mi) = mi.def isa Method ? TW._owner_package(mi.def.module) : mi.def
sh(x, n = 170) = first(replace(string(x), r"\s+" => " "), n)
line_of(s::Site) = try (fr = TW._written_frames(s.src.debuginfo, s.idx); isempty(fr) ? "?" : string(CC.get_ci_mi === nothing ? "" : "", fr[end][1] isa Core.MethodInstance ? string(fr[end][1].def) : fr[end][1])) catch; "?" end
call_of(s::Site) = (st = s.src.code[s.idx]; Meta.isexpr(st, :(=)) && (st = st.args[2]; ); spt = CC.sptypes_from_meth_instance(s.mi); at = argts_of(s.mi, s.src);
    string("(", join([sh(CC.widenconst(CC.argextype(a, s.src, spt, at)), 60) for a in st.args], ", "), ")::", sh(CC.widenconst(s.src.ssavaluetypes[s.idx]), 40)))

function compare(name, sig; detail = 40, mode = :use)
    world = Base.get_world_counter()
    ms = Base._methods_by_ftype(sig, 1, world); mi = CC.specialize_method(ms[1])
    p = present(Any[mi], world); empty!(ASK); append!(ASK, keys(p.M))
    q = onepass(Any[mi], world; mode)
    P = mis_of(p.infos); Q = mis_of(q.infos)
    println("\n=== ", name, " (", mode, ")")
    println("present: rounds ", p.rounds, ", instances ", length(P), ", code instances inferred ", length(p.owner.codes), " (by round ", join(p.perround, " "), "), errors ", p.errors, ", ", round(p.t; digits = 2), " s")
    println("one pass: worklist steps ", q.steps, ", instances ", length(Q), ", code instances inferred ", length(q.owner.codes), ", inference ", round(q.tinf; digits = 2), " s, count ", round(q.tflow; digits = 2), " s (each step reads all code again)")
    pm = Set(m.def for m in P); qm = Set(m.def for m in Q)
    a = [m for m in P if !(m in Q)]; b = [m for m in Q if !(m in P)]
    inferred = Base.IdSet{Any}(); for c in q.owner.codes; push!(inferred, CC.get_ci_mi(c)); end
    inl = [m for m in a if m in inferred]; a = [m for m in a if !(m in inferred)]      # inferred, and its code only inlined
    hole = [m for m in a if !(m.def in qm)]
    println("instances of the present build only that the one pass inferred and inlined everywhere: ", length(inl))
    println("instances of the present build only: ", length(a), ", of them at a method the one pass never reaches: ", length(hole), "; of the one pass only: ", length(b), " (", count(m -> !(m.def in pm), b), " at a method the present build does not reach)")
    for m in first(hole, detail); println("  HOLE ", nameof(modof(m)), " ", sh(m.specTypes)); end
    for m in first([m for m in a if m.def in qm], detail ÷ 2); println("  other types ", nameof(modof(m)), " ", sh(m.specTypes)); end
    for m in first(b, detail ÷ 2); println("  one pass only ", nameof(modof(m)), " ", sh(m.specTypes)); end
    println("members, per place type a split was made at: present / one pass by use / types made")
    for X in sort!(collect(ASK); by = string)
        miss = [t for t in p.M[X] if !any(u -> u === t, q.M[X])]
        println("  ", sh(X, 90), ": ", length(p.M[X]), " / ", length(q.M[X]), " / ", length(q.MM[X]), isempty(miss) ? "" : string("  MISSED: ", join(sh.(miss, 80), "; ")))
    end
    k = Dict{Symbol,Int}(); for (s, a) in q.answers; k[a[1]] = get(k, a[1], 0) + 1; end
    println("open calls ", length(q.sites), ": ", join(sort!(["$x $n" for (x, n) in k]), ", "), "; Julia's special calls left: ", length(q.special))
    own = Dict{Any,Int}(); for s in q.sites; o = nameof(modof(s.mi)); own[o] = get(own, o, 0) + 1; end; println("  by the owner of the code: ", own)
    for (s, a) in Iterators.take(((s, a) for (s, a) in q.answers if a[1] !== :ok), detail)
        println("  ", a[1], a[1] === :none ? string(" at argument ", a[2] - 1) : string(" ", a[3], a[1] === :many ? string(" ", a[5]) : ""), "  ", nameof(modof(s.mi)), " ", sh(s.mi.def, 60), "  ", call_of(s))
    end
    println("open calls whose result keeps no type, by step (what no declaration states):")
    for s in sort([s for s in q.sites if !CC.closed_keeps_type(CC.widenconst(s.src.ssavaluetypes[s.idx]))]; by = s -> s.step)[1:min(end, 3detail)]
        println("  step ", s.step, " ", q.answers[s][1], " ", q.answers[s][4], "  ", nameof(modof(s.mi)), " ", sh(s.mi.def, 50), "  ", call_of(s))
    end
    for s in first(q.special, detail); println("  special ", nameof(modof(s.mi)), " ", sh(s.mi.def, 60), "  ", call_of(s)); end
    return p, q
end
