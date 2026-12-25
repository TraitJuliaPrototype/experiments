# empties.jl: how many instances the reached code names that have no code of the check's (kept, and from nothing)
push!(ARGS, "debug"); include(joinpath(@__DIR__, "random.jl"))
function empties(k, w, mi)
    seen, work, out = Base.IdSet{Any}(), Any[mi], Any[]
    while !isempty(work)
        m = pop!(work); m in seen && continue; push!(seen, m); cis = TW._check_codes(k, m, w); isempty(cis) && push!(out, m)
        for c in cis, e in c.edges; e isa Core.CodeInstance && (e = CC.get_ci_mi(e)); e isa Core.MethodInstance && push!(work, e); end
    end
    return length(seen), out
end
for how in ("kept", "from nothing"), (n, S) in ("target" => M1, "second" => M2)
    how == "kept" || (TW._drop_kept_checks!(); keeping!(false))
    ask(S); k = only(c for c in values(TW._CHECKS_KEPT) if c isa CC.ClosedCheck); m = Base._which(S)
    t = time_ns(); a, out = empties(k, Base.get_world_counter(), CC.specialize_method(m.method, m.spec_types, m.sparams)); println(how, " ", n, ": ", a, " instances, without code ", length(out), ", walked in ", (time_ns() - t) ÷ 10^6, " ms")
    foreach(m -> println("   ", first(string(m), 180)), first(out, 25))
end
