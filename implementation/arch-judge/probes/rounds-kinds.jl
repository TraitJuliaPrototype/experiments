# rounds-kinds.jl (S2, proposal 1): which call sites note the instances that a check's later rounds infer again.
# The first check of the target program, as dossier/check.jl runs it. `note_closed_operation!` is replaced in the running
# compiler (as wt/mem-exp/implementation/mem/trial.jl lays its trial: no build of Julia) by one that keeps the return
# addresses of its caller; `closed_build_reinfer!` is wrapped to keep the list of instances each round ends.
# A site's kind, by the line of `abstractinterpretation.jl` (julia `next` f62ad2edb9):
#   declared   1960: an operation's call with a declared result. The call's type and effects do not depend on the members.
#   in-split   2033 below 1994: the call at the union of members that the declared site lays. Its join is checked against
#              the declared result and is not the caller's type.
#   set-arg    2033 otherwise: a call outside a contract at a value known by its trait. The call's type is the join.
#   callable-S 5363: a call of a `Callable{A,S}`: the type is `S`.
#   callable   5391: a call of a bare `Callable`: the type is the join.
#   caught     909: the type of a caught value: the members of `Exception` by use.
const TREE = "/p/projects/coen/julia-trait-bound/wt/ends-julia"
let src = read(joinpath(TREE, "Compiler", "src", "abstractinterpretation.jl"), String)
    m = match(r"\nfunction closed_build_reinfer!\(.*?\nend\n"s, src)
    orig = Meta.parse(replace(m.match, "function closed_build_reinfer!(" => "function jk0_closed_build_reinfer!("))
    Core.eval(Core.Compiler, quote
        const JK_NOTES = IdDict{Any,Any}()       # an instance => the return addresses of each note
        const JK_ROUNDS = Any[]                  # per round: the instances ended
        const JK_BT = $(Base.backtrace)
        function note_closed_operation!(sv::AbsIntState)
            bt = JK_BT()
            frame = sv
            while true
                mi = frame_instance(frame)
                if mi isa MethodInstance
                    push!(closed_tables().operation_instances, mi)
                    push!(get!(() -> Any[], JK_NOTES, mi)::Vector{Any}, bt)
                end
                (frame isa InferenceState && is_cached(frame)) && break
                frame = frame_parent(frame)
                frame === nothing && break
            end
            return nothing
        end
        $orig
        function closed_build_reinfer!(world::UInt, stale::Union{Nothing,IdSet{Any}} = nothing, @nospecialize(owner = nothing))
            push!(JK_ROUNDS, Any[mi for mi in closed_tables().operation_instances])
            return jk0_closed_build_reinfer!(world, stale, owner)
        end
    end)
end
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())

using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const TW = TraitWorld
const DOSSIER = "/p/projects/coen/julia-trait-bound/wt/judge-exp/implementation/arch/dossier"
for p in split(read(joinpath(DOSSIER, "session-next.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
sig = Base.signature_type(Base.invokelatest(getglobal, Main, :main), (Vector{String},))
const CC = Core.Compiler
const KINDCACHE = Dict{Any,String}()
function kind_of(bt)
    lines = Tuple{Symbol,Int}[]
    for ip in bt
        ip isa Ptr || continue
        for fr in Base.StackTraces.lookup(ip)
            endswith(String(fr.file), "abstractinterpretation.jl") || continue
            fr.func === :note_closed_operation! && continue
            push!(lines, (fr.func, fr.line))
        end
        length(lines) >= 6 && break
    end
    isempty(lines) && return "unknown"
    f, l = lines[1]
    f === :closed_caught_type && return "caught"
    1955 <= l <= 1965 && return "declared"
    5358 <= l <= 5368 && return "callable-S"
    5386 <= l <= 5396 && return "callable"
    if 2028 <= l <= 2038
        return any(x -> 1990 <= x[2] <= 2000, lines[2:end]) ? "in-split" : "set-arg"
    end
    return "other:$f:$l"
end
kind(bt) = get!(() -> kind_of(bt), KINDCACHE, bt[1:min(end, 24)])
function report(title)
    notes = CC.JK_NOTES; rounds = CC.JK_ROUNDS
    kinds = IdDict{Any,Set{String}}()
    total = Dict{String,Int}()
    for (mi, bts) in notes
        s = Set{String}()
        for bt in bts; k = kind(bt); push!(s, k); total[k] = get(total, k, 0) + 1; end
        kinds[mi] = s
    end
    println("== ", title, ": ", length(notes), " instances noted, ", sum(values(total); init = 0), " notes by kind: ", sort(collect(total); by = last, rev = true))
    indep = Set(["declared", "in-split", "callable-S"])
    for (i, r) in enumerate(rounds)
        n = length(r); d = count(mi -> haskey(kinds, mi) && issubset(kinds[mi], indep), r); u = count(mi -> !haskey(kinds, mi), r)
        cached = count(mi -> isdefined(mi, :cache), r)
        println("  round ", i, " ends ", n, " instances (", cached, " with code): ", d, " noted only where the type does not depend on the members, ", n - d - u, " noted at a join too, ", u, " noted before this check")
    end
    combos = Dict{String,Int}()
    for (mi, s) in kinds; c = join(sort(collect(s)), "+"); combos[c] = get(combos, c, 0) + 1; end
    println("  instances by the kinds of their notes: ", sort(collect(combos); by = last, rev = true))
    # the instances noted at a join: where
    js = [(mi, s) for (mi, s) in kinds if !issubset(s, indep)]
    println("  the instances noted at a join, by the module of their method: ", sort(collect(pairs(foldl((d, x) -> (k = string(parentmodule(x[1].def isa Method ? x[1].def.module : x[1].def)); d[k] = get(d, k, 0) + 1; d), js; init = Dict{String,Int}()))); by = last, rev = true))
    for (mi, s) in first(js, 25); println("    ", join(sort(collect(s)), "+"), "  ", first(string(mi), 200)); end
end
now_() = ccall(:jl_hrtime, UInt64, ()) / 1e9
TW._build_base()
for n in ("the first check", "the same again after the kept checks are dropped")
    empty!(CC.JK_NOTES); empty!(CC.JK_ROUNDS)
    a = now_(); r = TW.fully_typed_by_type(sig; beside = TW._beside_main()); b = now_()
    println(n, ": ", round(b - a; digits = 2), " s (the first compiles the changed compiler), ", TW.isfullytyped(r) ? "fully typed" : "REFUSED")
    report(n)
    TW._drop_kept_checks!()
end
