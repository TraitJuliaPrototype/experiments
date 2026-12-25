# order.jl <edit's signature>: after an edit (random.jl), checks from nothing whose work begins with other instances of what the program reaches, SEEDS of them: does
# a report depend on the order of inference alone, with no kept code? Runs on the base (`b.sh`) and on the stage. KEPT=1: also the stage's check with kept code
const SIG = ARGS[1]; empty!(ARGS); push!(ARGS, "debug"); include(joinpath(@__DIR__, "random.jl"))
mi_of(S) = (m = Base._which(S); CC.specialize_method(m.method, m.spec_types, m.sparams))
fresh() = (TW._drop_kept_checks!(); isdefined(TW, :_PROGRAM_ENTRY) && (TW._PROGRAM_ENTRY[] = nothing))
sites(r) = sort!([string(s.file, ":", s.line, " ", replace(string(s.call), r"\s+" => " ")) for s in r.sites])
# (a statement's number is no part of a call)
plain(s) = replace(s, r"%\d+" => "%")
refusals(r) = sort!(plain.(string.(r.refusals)))
function run()
    get(ENV, "KEPT", "") == "" || (global K_ = ask(M)[1])
    fresh(); keeping!(false); a = ask(M)[1]
    k = only(c for c in values(TW._CHECKS_KEPT) if c isa CC.ClosedCheck)
    all = unique(Any[CC.get_ci_mi(ci).specTypes for (ci) in reached_of(k)]); filter!(isdispatchtuple, all); sort!(all; by = string)
    println("from nothing: ", isfullytyped(a), ", sites ", length(a.sites), ", refusals ", length(a.refusals), ", instances ", length(all))
    say(what, r) = println(what, ": ", isfullytyped(r), ", sites ", length(r.sites), ", the same sites ", plain.(sites(r)) == plain.(sites(a)), ", refusals ", length(r.refusals), ", the same refusals ", refusals(r) == refusals(a), ", the same text ", text(r) == text(a))
    get(ENV, "KEPT", "") == "" || say("kept", K_)
    for seed in 1:parse(Int, get(ENV, "SEEDS", "4"))
        fresh(); r = TW.fully_typed_by_type(M; beside = Any[TW._beside_main(); rand(Xoshiro(seed), all, 60)]); say("order $seed", r)
    end
end
function reached_of(k)
    out = Any[]; seen = Base.IdSet{Any}(); w = Base.get_world_counter(); m = Base._which(M)
    work = Any[CC.specialize_method(m.method, m.spec_types, m.sparams)]
    while !isempty(work)
        mi = pop!(work); mi in seen && continue; push!(seen, mi)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            if ci.owner === k && ci.max_world == typemax(UInt)
                push!(out, ci); for e in ci.edges; e isa Core.CodeInstance && (e = CC.get_ci_mi(e)); e isa Core.MethodInstance && push!(work, e); end; break
            end
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
    return out
end
const w1 = Base.get_world_counter()
S = Core.eval(Main, Meta.parse(SIG)); Core.eval(Main, edit(mi_of(S))); Base.invoke_in_world(w1, run)
