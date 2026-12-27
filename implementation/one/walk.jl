# E-1015, part 1b: which compiled or inferred instances would rule D refuse? Loaded before a program (`julia -L walk.jl …`); at its end it
# walks every method of the session and writes WALK_OUT (a file per process: `<WALK_OUT>.<pid>`).
#   INST  an instance of a method of a fully typed module (`mode` 1 or 2; 0: of a port without the mode) at a dispatch tuple, one of whose variables is no single type
#   WIDE  the same at a signature that is no dispatch tuple but was compiled (Julia compiled one code for several types: what ran is not known)
#   ANON  the same for a variable without a name: `Vector{<:X}` (`ANON<:`), a parameter that the signature does not say (`ANONopen`)
#   MEMB  a membership in use whose pattern's variable is bound so: the member's type, the trait, the declaring module, where it was seen
#   SUM   counts
module Walk
const CC = Base.Compiler
const PORTS = (:TraitTables, :TraitCSV, :TraitMakie, :TraitDifferentialEquations)
const HOOKED = Set{Tuple{Any,Any}}()
tw() = (for (k, m) in Base.loaded_modules; k.name == "TraitWorld" && return m; end; nothing)
unwrap(@nospecialize T) = Base.unwrap_unionall(T)
istrait(@nospecialize T) = T isa Type && T !== Union{} && Base.invokelatest(tw()._istrait_type, T)::Bool
isbox(@nospecialize T) = (u = unwrap(T); u isa DataType && u.name === unwrap(Core.Dynamic).name)
"The predicate of D: `:ok`, `:bottom` (kept apart), or why the binding is no single type."
function why(TW, @nospecialize b)
    b isa TypeVar && return :unbound
    b isa Type || return :ok
    b === Union{} && return :bottom
    b === Any && return :Any
    if b isa Union
        us = Base.uniontypes(b)
        return Missing in us ? :missing_union : Nothing in us ? :nothing_union : :other_union
    end
    u = unwrap(b)
    u isa DataType && u.name === Type.body.name && return :ok              # (`Type{T}`: a leaf to Julia's own diagonal rule)
    if isbox(b)
        b isa DataType || return :abstract
        X = b.parameters[1]
        return holds_self(TW, X) ? :box_self : :box                       # (`:box`: allowed; printed so that the reader sees every box's trait)
    end
    istrait(b) && return :trait
    isconcretetype(b) && return :ok
    return u isa DataType && u.name === Tuple.name ? :tuple : b isa UnionAll ? :unionall : :abstract
end
# (the library's predicate; `Vector{Self}` as a result, finding 1184, it does not see: hence the rows `box`)
function holds_self(TW, @nospecialize X)
    u = unwrap(X)
    u isa DataType && u.name === unwrap(Core.All).name && return any(c -> holds_self(TW, c), TW._components(X))
    return try Base.invokelatest(TW._same_type_trait, X) catch; false end
end
txt(@nospecialize(x), n = 260) = first(replace(string(x), r"\s+" => " ", "\t" => " "), n)
standin(@nospecialize s) = occursin("Opaque", string(s)) || occursin("StandIn", string(s))
at(m::Method) = string(m.module, "\t", basename(string(m.file)), ":", m.line, "\t", m.name)
"Who calls the instance: the first callers up its edges that are no code of Julia's; `(dispatched)` where no compiled code calls it."
function callers(mi, mode)
    seen = Set{Any}([mi]); work = Any[mi]; out = Set{String}()
    while !isempty(work) && length(seen) < 400 && length(out) < 4
        x = pop!(work)
        isdefined(x, :backedges) || continue
        for e in x.backedges
            c = e isa Core.CodeInstance ? CC.get_ci_mi(e) : e
            c isa Core.MethodInstance && !(c in seen) || continue
            push!(seen, c)
            d = c.def
            if d isa Module; push!(out, "top level of $d")
            elseif Base.moduleroot(d.module) in (Base, Core); push!(work, c)
            else push!(out, string(d.module, ".", d.name, " ", basename(string(d.file)), ":", d.line)) end
        end
    end
    return isempty(out) ? "(dispatched)" : join(sort!(collect(out)), "; ")
end
function run_(io)
    TW = tw(); TW === nothing && return println(io, "SUM\tno TraitWorld")
    world = Base.get_world_counter(); n = Dict{Any,Int}(); pairs = Set{Any}()
    bump(k) = n[k] = get(n, k, 0) + 1
    modes = IdDict{Module,Int}()
    mode(M) = get!(() -> (k = try Base.invokelatest(TW._module_mode, M) catch; 0 end; k == 0 && !(nameof(Base.moduleroot(M)) in PORTS || nameof(Base.moduleroot(M)) in (:ODECore, :TraitRodas, :TraitNonlinearSolve, :TraitIndexing, :TraitImplicit, :TraitLinSolvers, :TraitNLSolvers)) ? -1 : k), modes, M)
    rows = String[]
    Base.visit(Core.methodtable) do m
        m isa Method || return true
        k = Base.moduleroot(m.module) in (Base, Core) || within(m.module, TW) ? -1 : mode(m.module)
        k >= 0 && bump(("methods", k))
        for mi in Base.specializations(m)
            sig = mi.specTypes; standin(sig) && continue
            compiled = false; inferred = false
            c = isdefined(mi, :cache) ? mi.cache : nothing
            while c isa Core.CodeInstance
                c.owner === nothing && (inferred = true; compiled |= c.invoke != C_NULL)
                c = isdefined(c, :next) ? c.next : nothing
            end
            inferred || continue
            dt = Base.isdispatchtuple(sig)
            dt && places!(pairs, m, sig, k >= 0 ? string("an argument of ", m.module, ".", m.name) : "an argument of Base's or the library's code")
            k >= 0 || continue
            (dt || compiled) || (bump(("left out: inferred only, at abstract types", k)); continue)
            bump((dt ? "instances at a dispatch tuple" : "compiled at a wider signature", k))
            vs = TypeVar[]; s = m.sig; while s isa UnionAll; push!(vs, s.var); s = s.body; end
            for (v, b) in zip(vs, mi.sparam_vals)
                w = why(TW, b)
                w === :ok && continue
                w === :unbound && (bump(("a variable left unbound", k)); continue)
                w === :bottom && bump(("a variable bound to Union{}", k))
                push!(rows, join((dt ? "INST" : "WIDE", w, "mode $k", compiled ? "compiled" : "inferred", at(m), v.name, txt(b), txt(sig), callers(mi, mode)), "\t"))
            end
            dt && k > 0 && unnamed!(rows, TW, m, mi, sig, k, compiled, mode)
        end
        true
    end
    foreach(r -> println(io, r), unique!(sort!(rows)))
    for (S, X) in HOOKED; push!(pairs, (S, X, "the member hook (a first use)")); end
    memberships!(io, TW, pairs, mode, world)
    for (k, c) in sort!(collect(n); by = string); println(io, "SUM\t", k[1], "\tmode ", k[2], "\t", c); end
end
# the variables that have no name in the `where`: `Vector{<:X}` (`<:`) and a parameter not said (`c::Iterable`, `v::Vector`: `open`), at the argument's type
function unnamed!(rows, TW, m, mi, @nospecialize(sig), k, compiled, mode)
    ps = unwrap(m.sig).parameters; qs = sig.parameters
    for i in 2:length(qs)
        P = i <= length(ps) ? ps[i] : ps[end]
        P isa Core.TypeofVararg && (P = isdefined(P, :T) ? P.T : Any)
        P isa TypeVar && (P = P.ub)
        P isa UnionAll && !Base.has_free_typevars(P) && qs[i] isa DataType || continue
        vs = TypeVar[]; s = P; while s isa UnionAll; push!(vs, s.var); s = s.body; end
        env = Vector{Any}(undef, length(vs))
        ccall(:jl_subtype_env, Cint, (Any, Any, Ptr{Any}, Cint), qs[i], P, env, length(vs)) != 0 || continue
        for (j, v) in enumerate(vs)
            isassigned(env, j) || continue
            w = why(TW, env[j]); (w === :ok || w === :box || w === :unbound || w === :bottom) && continue
            push!(rows, join((startswith(string(v.name), '#') ? "ANON<:" : "ANONopen", w, "mode $k", compiled ? "compiled" : "inferred", at(m), txt(P, 90), txt(env[j]), txt(sig), callers(mi, mode)), "\t"))
        end
    end
end
within(m::Module, R) = m === R || (parentmodule(m) !== m && within(parentmodule(m), R))
# the concrete types that stand at a trait in a call: an argument at the trait, at a variable under it, at a box's constructor, or put into a container of it
function places!(pairs, m, @nospecialize(sig), where_)
    ps = unwrap(m.sig).parameters; qs = sig.parameters
    add(S, X) = S isa DataType && isconcretetype(S) && !isbox(S) && S.name !== unwrap(Core.Compiled).name && push!(pairs, (S, X, where_))
    if qs[1] isa DataType && qs[1].name === Type.body.name && isbox(qs[1].parameters[1]) && length(qs) == 2
        B = qs[1].parameters[1]; B isa DataType && add(qs[2], B.parameters[1]); return
    end
    for i in 2:length(qs)
        P = i <= length(ps) ? ps[i] : ps[end]
        P isa Core.TypeofVararg && (P = isdefined(P, :T) ? P.T : Any)
        P isa TypeVar && (P = P.ub)
        P isa Type && istrait(P) && add(qs[i], P)
        if qs[i] isa DataType && qs[i] <: AbstractArray
            E = eltype(qs[i]); E isa Type && istrait(E) && for j in 2:length(qs); j != i && qs[j] isa DataType && qs[j] <: E && add(qs[j], E); end
        end
    end
end
function memberships!(io, TW, pairs, mode, world)
    seen = Dict{String,Set{String}}(); held = Set{Any}()
    for (S, X, where_) in pairs
        standin(S) && continue
        for c in (unwrap(X) isa DataType && unwrap(X).name === unwrap(Core.All).name ? (try TW._components(X) catch; Any[] end) : Any[X])
            W = unwrap(c); W isa DataType || continue
            ms = try Base._methods_by_ftype(Tuple{typeof(Core.implements), Type{<:W.name.wrapper}, Type{S}}, -1, world) catch; nothing end
            ms isa Vector || continue
            for mm in ms
                mm.method.sig === Tuple{typeof(Core.implements), Any, Any} && continue
                push!(held, (S, W.name))
                for (i, b) in enumerate(mm.sparams)
                    w = why(TW, b); (w === :ok || w === :box || w === :unbound || w === :bottom) && continue
                    M = mm.method.module
                    own = Base.moduleroot(M) in (Base, Core) || within(M, TW) ? "Base's or the library's" : string("mode ", mode(M))
                    push!(get!(Set{String}, seen, join((w, own, at(mm.method), W.name.name, txt(S), txt(b)), "\t")), where_)
                end
            end
        end
    end
    for (k, ws) in sort!(collect(seen); by = first); println(io, "MEMB\t", k, "\t", join(first(sort!(collect(ws)), 4), "; ")); end
    println(io, "SUM\tmemberships in use (member's type, trait)\t\t", length(held))
end
hook(@nospecialize(T), @nospecialize(X)) = (push!(HOOKED, (T, X)); Base.invokelatest(tw()._member_hook, T, X))
function __arm(_ = nothing)
    tw() === nothing || ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
end
push!(Base.package_callbacks, __arm)
atexit() do
    haskey(ENV, "WALK_OUT") || return
    open(io -> (println(io, "# ", join(Base.ARGS, " "), " | ", Base.PROGRAM_FILE); try Base.invokelatest(run_, io) catch e; println(io, "ERROR\t", first(sprint(showerror, e, catch_backtrace()), 1500)) end), string(ENV["WALK_OUT"], ".", getpid()), "w")
end
end
