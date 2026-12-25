# order.jl <edit's signature>: after an edit (random.jl), checks from nothing whose work begins with other instances of what the program reaches, SEEDS of them: does
# a report depend on the order of inference alone, with no kept code? Runs on the base (`b.sh`) and on the stage. KEPT=1: also the stage's check with kept code
const SIG = ARGS[1]; empty!(ARGS); push!(ARGS, "debug"); include(joinpath(@__DIR__, "random.jl"))
mi_of(S) = (m = Base._which(S); CC.specialize_method(m.method, m.spec_types, m.sparams))
fresh() = (TW._drop_kept_checks!(); isdefined(TW, :_PROGRAM_ENTRY) && (TW._PROGRAM_ENTRY[] = nothing))
sites(r) = sort!([string(s.file, ":", s.line, " ", replace(string(s.call), r"\s+" => " ")) for s in r.sites])
names(r) = sort!([string(x[1]) for x in r.by_name])
minus(a, b) = (d = copy(a); for z in b; i = findfirst(==(z), d); i === nothing || deleteat!(d, i); end; d)
function say(what, r, a)
    x, y = sort!(call_of.(r.refusals)), sort!(call_of.(a.refusals)); p, q = minus(x, y), minus(y, x)
    println(what, ": ", isfullytyped(r), ", refusals ", length(x), " (", length(p), " more, ", length(q), " fewer), by name ", length(r.by_name), names(r) == names(a) ? "" : string(" (more ", minus(names(r), names(a)), ", fewer ", minus(names(a), names(r)), ")"),
        ", raising ", length(r.raising), ", no method ", length(r.nomethods), ", decides the same ", decides(r) == decides(a), ", text ", text(r) == text(a))
    get(ENV, "CALLS", "") == "" || (foreach(z -> println("    more: ", first(z, 220)), first(p, 5)); foreach(z -> println("    fewer: ", first(z, 220)), first(q, 5)))
end
function run()
    get(ENV, "KEPT", "") == "" || (global K_ = ask(M)[1])
    fresh(); keeping!(false); a = ask(M)[1]
    k = only(c for c in values(TW._CHECKS_KEPT) if c isa CC.ClosedCheck)
    all = unique(Any[CC.get_ci_mi(ci).specTypes for (ci) in reached_of(k)]); filter!(isdispatchtuple, all); sort!(all; by = string)
    println("instances ", length(all)); say("from nothing", a, a)
    get(ENV, "KEPT", "") == "" || say("kept", K_, a)
    for seed in 1:parse(Int, get(ENV, "SEEDS", "4"))
        fresh(); r = TW.fully_typed_by_type(M; beside = Any[TW._beside_main(); rand(Xoshiro(seed), all, 60)]); say("order $seed", r, a)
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
S = Core.eval(Main, Meta.parse(SIG)); get(ENV, "KEPT", "") == "" || ask(M); Core.eval(Main, edit(mi_of(S))); Base.invoke_in_world(w1, run)
