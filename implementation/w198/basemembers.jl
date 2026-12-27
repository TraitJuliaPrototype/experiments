# w198 (W-198, open issue 314; traits §10.4, §5.10): the member check over every declared membership of Base's sets.
#
# The sets: every open set whose TypeName belongs to Core, Base or the library's BaseTraits (the library declares
# Base's types members of its own collection traits). The memberships: every entry in force of those sets, read from
# the runtime (`jl_set_entries_at`), but the kept forms (`Dynamic{Z}`, `Compiled{Z}`: the box, checked where a value is
# boxed). Each entry's member is expanded to concrete types:
# - a concrete type: itself;
# - a family (`Rational{S} where S<:…`): every instance at the types its variable's bound lists, where the bound is a
#   union of types; else the sample types below that are its instances;
# - an abstract type: the sample types below it;
# - a set (`IntegerLike` at `Equatable`): the set's own members, expanded the same way ("through" the set).
# For each (member, set) pair, two verdicts, each by the library loaded in this process:
# - **hook:** the member hook (`TraitWorld._member_hook`), what a session and a closed build's queue run at the member's
#   first use (compiler §10.4); a concrete member a declaration made has nothing to check there;
# - **check:** the membership's check (`TraitWorld.check_member`, the trait's instance at the member as the entry states
#   it), what `@implement X T` runs; not run for a pair through a set (the set's own members' checks hold its
#   supertraits, traits §4.5).
# Output: a line per pair, `basemember: <T> at <X> [<how>]: hook <verdict>; check <verdict>`, then a line per set and
# the totals (`basemembers: … pairs; hook … failed; check … failed`).
#     julia --project=<TraitWorld> basemembers.jl            (BASEMEMBERS_QUIET=1: the failures and the totals only)
# The gate n125 includes this file and calls `base_member_pairs` and `run_base_member_checks`.
using TraitWorld, LinearAlgebra, Dates

const _BM_TW = TraitWorld

_bm_isset(@nospecialize(x)) = x isa Type && (u = Base.unwrap_unionall(x); u isa DataType && ccall(:jl_is_open_set, Cint, (Any,), u) != 0)

"the open sets whose TypeName belongs to Core, Base or the library's BaseTraits"
function base_sets()
    out = Any[]
    for M in (Core, Base, _BM_TW.BaseTraits), n in sort!(collect(names(M; all = true)))
        isdefined(M, n) || continue
        x = getglobal(M, n)
        _bm_isset(x) || continue
        u = Base.unwrap_unionall(x)::DataType
        u.name.module === M || continue
        any(y -> y === u.name.wrapper, out) || push!(out, u.name.wrapper)
    end
    return out
end

# The sample types an abstract member or a family whose variable is not bounded by a union is expanded to
_bm_universe() = begin
    A = [2.0 1.0; 1.0 3.0]
    nums = Any[Bool, Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, UInt128, BigInt,
               Float16, Float32, Float64, BigFloat]
    Any[nums..., Base.Option{Float64}, Base.Option{String}, Rational{Int}, Rational{BigInt}, Complex{Int}, ComplexF64, Complex{Rational{Int}},
        Char, String, SubString{String}, Symbol, Nothing, Missing,
        Vector{Int}, Vector{Float64}, Vector{String}, Vector{Any}, Vector{Rational{Int}}, Matrix{Float64}, Array{Int,3},
        UnitRange{Int}, Base.OneTo{Int}, StepRange{Int,Int}, typeof(0.0:0.5:1.0), BitVector, BitMatrix,
        typeof(view([1, 2, 3], 1:2)), typeof(view([1.0, 2.0], 1:2)),
        Dict{String,Int}, Dict{Symbol,Any}, IdDict{Any,Any}, Set{Int}, Set{String}, BitSet,
        Channel{Int}, typeof(eachline(IOBuffer("a\nb"))), typeof(Iterators.Stateful([1, 2, 3])),
        typeof(lu(A)), typeof(cholesky(A)), typeof(cholesky(A, RowMaximum())), typeof(qr(A)), typeof(qr(A, ColumnNorm())),
        typeof(qr(BigFloat.(A))),
        typeof(lq(A)), typeof(bunchkaufman(Symmetric(A))),
        typeof(ldlt(SymTridiagonal([2.0, 3.0], [1.0]))), typeof(svd(A)),
        Diagonal{Float64,Vector{Float64}}, UpperTriangular{Float64,Matrix{Float64}}, LowerTriangular{Float64,Matrix{Float64}},
        Bidiagonal{Float64,Vector{Float64}},
        Date, DateTime, Time, Day, Hour, Dates.CompoundPeriod]
end

_bm_kept(@nospecialize(P)) = (c = Base.unwrap_unionall(P); c isa DataType &&
    (c.name === Base.unwrap_unionall(Core.Dynamic).name || c.name === Base.unwrap_unionall(Core.Compiled).name))

# the concrete instances of a member pattern
function _bm_instances(@nospecialize(P), U::Vector{Any})
    P isa DataType && isconcretetype(P) && return Any[P]
    if P isa Union
        out = Any[]
        for p in Base.uniontypes(P); append!(out, _bm_instances(p, U)); end
        return out
    end
    if P isa UnionAll
        v = P.var
        if v.ub isa Union || (v.ub isa UnionAll && !_bm_isset(v.ub))
            out = Any[]
            for t in _bm_instances(v.ub, U)
                (v.lb <: t && t <: v.ub) || continue
                Q = try P{t} catch; continue end
                append!(out, _bm_instances(Q, U))
            end
            return out
        end
    end
    return Any[T for T in U if T isa DataType && isconcretetype(T) && T <: P]
end

# `I` (an entry's instance, in the variables of its member pattern `P`) at the member `T`
function _bm_instance_at(@nospecialize(T), @nospecialize(P), @nospecialize(I))
    Base.has_free_typevars(I) || return I
    ti, vals = ccall(:jl_type_intersection_with_env, Any, (Any, Any), T, P)::Core.SimpleVector
    tvs = Any[]
    p = P
    while p isa UnionAll
        push!(tvs, p.var); p = p.body
    end
    R = I
    for k in 1:length(tvs)
        R = _BM_TW._subst_tv(R, tvs[k], vals[k])
    end
    return R
end

# the members of the set `X` by its entries in force, each `(T, P, I, how, declarer, via)`: `P` and `I` the entry's
# member pattern and instance, `via` the set `T` is a member through (`nothing`: an entry of `X` names it)
function _bm_members(@nospecialize(X), U::Vector{Any}, depth::Int = 0)
    out = Any[]
    depth > 4 && return out
    for e in ccall(:jl_set_entries_at, Any, (Any,), X)
        getfield(e, :max_world) == typemax(UInt64) || continue
        P, I = getfield(e, :member), getfield(e, :instance)
        _bm_kept(P) && continue
        by = getfield(e, :by)
        how = _BM_TW.How(by isa Symbol ? by : nothing)
        core = Base.unwrap_unionall(P)
        if core isa DataType && _bm_isset(core.name.wrapper)
            S = core.name.wrapper              # a set as a member: its own members are members, through it
            for r in _bm_members(S, U, depth + 1)
                push!(out, (r[1], r[2], r[3], r[4], r[5], r[6] === nothing ? S : r[6]))
            end
            continue
        end
        for T in _bm_instances(P, U)
            push!(out, (T, P, I, how, getfield(e, :declarer), nothing))
        end
    end
    return out
end

"""
    base_member_pairs() -> Vector{NamedTuple}

Every (member, set) pair of the declared memberships of Base's sets, with the trait's instance at the member (for a
direct pair), how the member serves it, the entry's declarer and member pattern, and the set it is a member through
(`nothing`: directly). One pair per (member, set, through, instance).
"""
function base_member_pairs()
    U = _bm_universe()
    pairs = NamedTuple[]
    seen = Set{Any}()
    for X in base_sets()
        X === Core.Callable && continue   # no contract at a member: its signature is checked at the box (traits §9)
        for (T, P, I, how, decl, via) in _bm_members(X, U)
            inst = via === nothing ? _bm_instance_at(T, P, I) : nothing
            k = (T, X, via, inst)
            k in seen && continue
            push!(seen, k)
            push!(pairs, (member = T, set = X, instance = inst,
                          how = how, declarer = decl, pattern = P, via = via))
        end
    end
    return pairs
end

"""
    uncovered_entries(pairs) -> Vector{String}

The entries in force of Base's sets (but the kept forms and a set as a member) that no pair expands: a family or an
abstract type with no instance among the sample types. Each is a membership the checks above do not reach.
"""
function uncovered_entries(pairs)
    out = String[]
    for X in base_sets()
        X === Core.Callable && continue
        for e in ccall(:jl_set_entries_at, Any, (Any,), X)
            getfield(e, :max_world) == typemax(UInt64) || continue
            P = getfield(e, :member)
            _bm_kept(P) && continue
            core = Base.unwrap_unionall(P)
            (core isa DataType && _bm_isset(core.name.wrapper)) && continue
            any(q -> q.set === X && q.via === nothing && q.pattern === P, pairs) ||
                push!(out, string(P, " at ", getfield(e, :instance)))
        end
    end
    return out
end

_bm_msg(e) = first(replace(sprint(showerror, e), '\n' => ' '), 300)

"""
    run_base_member_checks(pairs; quiet = false) -> (hook_failed, check_failed, lines)

The member hook at every pair (first, as a session's first uses run it), then the membership's check at every direct
pair. Returns the failed pairs of each and the printed lines.
"""
function run_base_member_checks(pairs; quiet::Bool = false, io::IO = stdout)
    hookv = Vector{String}(undef, length(pairs))
    for (k, q) in enumerate(pairs)
        hookv[k] = try
            Base.invokelatest(_BM_TW._member_hook, q.member, q.set); "passed"
        catch e
            "failed: " * _bm_msg(e)
        end
    end
    checkv = Vector{String}(undef, length(pairs))
    for (k, q) in enumerate(pairs)
        if q.via !== nothing
            checkv[k] = "through $(nameof(q.via)): its members' checks"
            continue
        end
        checkv[k] = try
            _, _, problems = Base.invokelatest(_BM_TW.check_member, _BM_TW.bare(q.set), q.member; stated = q.instance, how = q.how)
            isempty(problems) ? "passed" : "failed: " * first(replace(join(problems, " | "), '\n' => ' '), 300)
        catch e
            "raised: " * _bm_msg(e)
        end
    end
    hook_failed = [pairs[k] for k in 1:length(pairs) if startswith(hookv[k], "failed")]
    check_failed = [pairs[k] for k in 1:length(pairs) if startswith(checkv[k], "failed") || startswith(checkv[k], "raised")]
    lines = String[]
    for (k, q) in enumerate(pairs)
        bad = !startswith(hookv[k], "passed") || startswith(checkv[k], "failed") || startswith(checkv[k], "raised")
        l = string("basemember: ", q.member, " at ", q.instance === nothing ? q.set : q.instance,
                   q.via === nothing ? "" : " (through $(nameof(q.via)))", q.how.by === nothing ? "" : " [by $(q.how.by)]",
                   " (declared by ", q.declarer, "): hook ", hookv[k], "; check ", checkv[k])
        push!(lines, l)
        (quiet && !bad) || println(io, l)
    end
    for X in unique!(Any[q.set for q in pairs])
        ks = [k for k in 1:length(pairs) if pairs[k].set === X]
        hf = count(k -> !startswith(hookv[k], "passed"), ks)
        cf = count(k -> startswith(checkv[k], "failed") || startswith(checkv[k], "raised"), ks)
        nd = count(k -> pairs[k].via === nothing, ks)
        l = string("basemembers at ", X, ": ", length(ks), " pairs (", nd, " direct); hook ", hf, " failed; check ", cf, " failed")
        push!(lines, l); println(io, l)
    end
    nd = count(q -> q.via === nothing, pairs)
    l = string("basemembers: ", length(pairs), " pairs (", nd, " direct) over ", length(unique(Any[q.set for q in pairs])),
               " sets; hook ", length(hook_failed), " failed; check ", length(check_failed), " failed")
    push!(lines, l); println(io, l)
    return hook_failed, check_failed, lines
end

if abspath(PROGRAM_FILE) == @__FILE__
    t0 = time()
    ps = base_member_pairs()
    println("basemembers: library ", pathof(TraitWorld), "; julia ", Base.GIT_VERSION_INFO.commit_short)
    run_base_member_checks(ps; quiet = get(ENV, "BASEMEMBERS_QUIET", "0") == "1")
    u = uncovered_entries(ps)
    println("basemembers: entries no pair reaches: ", length(u), isempty(u) ? "" : ": " * join(u, "; "))
    println("basemembers: ", round(time() - t0; digits = 1), " s")
end
