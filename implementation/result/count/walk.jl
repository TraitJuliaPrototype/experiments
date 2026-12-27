# E-1020, the count before the build. Loaded before a program (`julia -L walk.jl …`); at its end it reads every inferred instance of trait code
# again (its typed, unoptimized code) and writes a row per call of an operation: WALK_OUT.<pid>.
#   frame   `module`: a method of a trait module or `@facts`; `signature`: a method of a plain module with a trait in its signature
#   kind    `set`: a receiver known by its trait (asserted today); `proved`: known types, the result inferred within the declared one;
#           `unproved`: the two meet; `unused`: as `unproved`, a call whose value nothing reads (inference drops the type of such a result, so
#           nothing is known of it); `outside`: they do not; `any`: an argument known as `Any` or an abstract type that no declared signature holds
module Walk
const CC = Base.Compiler
tw() = (for (k, m) in Base.loaded_modules; k.name == "TraitWorld" && return m; end; nothing)
unwrap(@nospecialize T) = Base.unwrap_unionall(T)
txt(@nospecialize(x), n = 200) = first(replace(string(x), r"\s+" => " ", "\t" => " "), n)
within(m::Module, R) = m === R || (parentmodule(m) !== m && within(parentmodule(m), R))
openset(@nospecialize t) = ccall(:jl_has_open_set, Cint, (Any,), t) != 0
reads(@nospecialize(x), pc) = x isa Core.SSAValue ? x.id == pc : x isa Expr ? any(a -> reads(a, pc), x.args) : x isa Core.ReturnNode ? isdefined(x, :val) && reads(x.val, pc) :
    x isa Core.GotoIfNot ? reads(x.cond, pc) : x isa Core.PiNode ? reads(x.val, pc) : false
function sets()
    names = Base.IdSet{Core.TypeName}()
    for m in methods(Core.implements)
        ps = unwrap(m.sig).parameters
        length(ps) == 3 && ps[2] isa DataType && ps[2].name === Type.body.name || continue
        u = unwrap(ps[2].parameters[1]); u isa DataType && push!(names, u.name)
    end
    return names
end
function index()
    d = Dict{Any,Vector{Any}}()
    for n in sets()
        isdefined(n, :operations) || continue
        for e in n.operations; push!(get!(Vector{Any}, d, Core.Typeof(e[1])), (n, e)); end
    end
    return d
end
function run_(io)
    world = Base.get_world_counter(); ix = index(); n = Dict{Any,Int}(); TW = tw()
    bump(k...) = n[k] = get(n, k, 0) + 1
    println(io, "SUM\tfunctions with an operation\t", length(ix), "\tentries\t", sum(length, values(ix); init = 0), "\tmost at one function\t", maximum(length, values(ix); init = 0))
    rows = Dict{Any,Int}()
    ms = Method[]
    Base.visit(m -> (m isa Method && push!(ms, m); true), Core.methodtable)
    for m in ms
        jl = Base.moduleroot(m.module) in (Base, Core)
        frame = CC.method_policy(m) == CC.POLICY_FACTS ? "module" : openset(m.sig) ? "signature" : continue
        owner = jl ? "Julia" : TW !== nothing && within(m.module, TW) ? "library" : string(Base.moduleroot(m.module))
        for mi in Base.specializations(m)
            (isdefined(mi, :cache) && Base.isdispatchtuple(mi.specTypes)) || continue
            occursin("Opaque", string(mi.specTypes)) && continue
            c = mi.cache; ok = false
            while true; ok |= c.owner === nothing; isdefined(c, :next) || break; c = c.next; end
            ok || continue
            bump(frame, owner, "instances")
            src = try
                interp = CC.NativeInterpreter(world; facts = CC.mi_policy_facts(mi))
                CC.typeinf_code(interp, mi, false)
            catch; nothing end
            src isa Core.CodeInfo || (bump(frame, owner, "not read"); continue)
            sp = CC.VarState[CC.VarState(v isa TypeVar ? Any : (v isa Type ? Core.Const(v) : Core.Const(v)), false) for v in mi.sparam_vals]
            for (pc, st) in enumerate(src.code)
                ex = st isa Expr && st.head === :(=) ? st.args[2] : st
                ex isa Expr && ex.head === :call || continue
                ats = Any[]
                for a in ex.args; push!(ats, try CC.widenconst(CC.argextype(a, src, sp)) catch; Any end); end
                any(t -> t === Union{} || t isa Core.TypeofVararg, ats) && continue
                haskey(ix, ats[1]) || continue
                used = st isa Expr && st.head === :(=) || any(x -> reads(x, pc), src.code)
                rt = src.ssavaluetypes[pc]; rt = CC.widenconst(rt isa CC.LimitedAccuracy ? CC.ignorelimited(rt) : rt)
                at = Tuple{ats...}
                kind = nothing; R = nothing; X = nothing
                for (s, e) in ix[ats[1]]
                    at <: e[2] || continue
                    r = CC.operation_entry_result(e, at); r === nothing && continue
                    k = any(openset, ats[2:end]) ? "set" : rt <: r ? "proved" : typeintersect(rt, r) === Union{} ? "outside" : used ? "unproved" : "unused"
                    rank = Dict("proved" => 1, "set" => 2, "unused" => 3, "unproved" => 3, "outside" => 4)
                    (kind === nothing || rank[k] > rank[kind]) && (kind = k; R = r; X = s.name)
                end
                if kind === nothing
                    any(t -> !isconcretetype(t) && !(t isa DataType && t.name === Type.body.name), ats) || (bump(frame, owner, "no member"); continue)
                    kind = "any"
                end
                bump(frame, owner, kind)
                if kind in ("unproved", "outside", "any")
                    k = (kind, frame, owner, string(m.module, ".", m.name, " ", basename(string(m.file)), ":", m.line), string(ex.args[1]), txt(at), txt(rt), txt(R), X)
                    rows[k] = get(rows, k, 0) + 1
                end
            end
        end
    end
    for (k, c) in sort!(collect(rows); by = x -> string(x[1])); println(io, "ROW\t", join(k, "\t"), "\t", c); end
    for (k, c) in sort!(collect(n); by = string); println(io, "SUM\t", join(k, "\t"), "\t", c); end
end
atexit() do
    haskey(ENV, "WALK_OUT") || return
    tw() === nothing && return
    open(io -> (println(io, "# ", join(Base.ARGS, " "), " | ", Base.PROGRAM_FILE); try Base.invokelatest(run_, io) catch e; println(io, "ERROR\t", first(sprint(showerror, e, catch_backtrace()), 1500)) end), string(ENV["WALK_OUT"], ".", getpid()), "w")
end
end
