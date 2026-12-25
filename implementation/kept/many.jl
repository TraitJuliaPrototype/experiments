# many.jl ports|comp <entries> <seed>: `fully_typed` at many entries (rec's: the instances that the ports' images hold, or comp's 30 calls), one after another in a random
# order, with what the checks before each left, in this session and in others; then each from nothing, in another order. What decides is compared, and the text.
using TraitWorld, Random; ARGS_ = copy(ARGS); const TW_ = TraitWorld
src = read(joinpath(@__DIR__, "..", "rec", "orders.jl"), String); empty!(ARGS); append!(ARGS, [ARGS_[1], "check", "1", "2000"])
include_string(Main, replace(src, r"\nmain\(\)\s*$" => "\n"), joinpath(@__DIR__, "..", "rec", "orders.jl"))
es = sort!(entries(); by = m -> string(m.specTypes)); shuffle!(Xoshiro(1), es); es = es[1:min(end, parse(Int, ARGS_[2]))]
again() = TW_._EMPTY_ENTRY[]
ask(mi) = (t = @elapsed r = TW_.fully_typed_by_type(mi.specTypes); (r, t))
text(r) = sprint(show, r) * sprint(show, MIME("text/plain"), r)
call_of(s) = replace(s, r"%\d+" => "%", r"φ \([^)]*\)+" => "φ", r"\s+" => " ")
decides(r) = (isfullytyped(r), length(r.refusals), sort!([string(x[1]) for x in r.by_name]), length(r.raising), length(r.nomethods))
kept = IdDict{Any,Any}(); n = 0; tk = 0.0
for e in shuffle(Xoshiro(parse(Int, ARGS_[3])), es); a = again(); kept[e], t = ask(e); global n += again() !== a; global tk += t; end
println("loaded ", TW_._LIST_LOADED[] !== nothing, "; ", length(es), " entries, ", round(tk; digits = 2), " s, asked again from nothing ", n)
TW_._KEEP_CHECKS[] = false; d = v = x = ok = 0; tn = 0.0
for e in es
    TW_._drop_kept_checks!(); r, t = ask(e); k = kept[e]; global tn += t; global ok += isfullytyped(r)
    isfullytyped(r) == isfullytyped(k) || (global v += 1)
    text(r) == text(k) || (global x += 1)
    decides(r) == decides(k) && continue
    global d += 1; println("DIFFERENT ", first(string(e.specTypes), 200), "\n  kept: ", decides(k), "\n  from nothing: ", decides(r))
end
println("from nothing ", round(tn; digits = 2), " s; accepted ", ok, " of ", length(es), "; other verdicts ", v, "; other counts ", d, "; other texts ", x)
TW_._KEEP_CHECKS[] = true
