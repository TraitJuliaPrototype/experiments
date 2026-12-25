# undo.jl <signature> ...: edits (random.jl), each made, checked and taken back; after each the verdict against a check from nothing (in a process of its own state: the
# comparison is made last, for the first one that differs in what it accepts or in its text from the first check's)
const SIGS = copy(ARGS); empty!(ARGS); push!(ARGS, "debug"); include(joinpath(@__DIR__, "random.jl"))
mi_of(S) = (m = Base._which(S); CC.specialize_method(m.method, m.spec_types, m.sparams))
const first_ = text(ask(M)[1])
for s in SIGS
    mi = mi_of(Core.eval(Main, Meta.parse(s))); old = Set(methods_of(mi)); w = Base.get_world_counter(); Core.eval(Main, edit(mi))
    r = Base.invoke_in_world(w, ask, M)[1]; new = only(m for m in Base.invokelatest(methods_of, mi) if !(m in old)); Base.delete_method(new)
    b = ask(M)[1]
    println(text(b) == first_ ? "as before" : "NOT AS BEFORE", "  (edited: ", isfullytyped(r) ? "accepted" : "refused", ", taken back: ", isfullytyped(b) ? "accepted" : "refused", ")  ", s)
    text(b) == first_ || (println(first(text(b), 700)); flush(stdout); n = nothing_kept(); println("from nothing: ", text(n) == first_ ? "as before" : "not as before"); break)
end
