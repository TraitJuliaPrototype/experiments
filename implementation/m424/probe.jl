# m424 (E-790): one case: `f` compiled while the pair is no member, then a member, then ended, then a member again; and
# run in the world before the membership.      probe.jl <case> <plain|try>      (every case in one process: all.jl)
using TraitWorld
include("cases.jl")
short(v) = v isa String ? v : "made"
call(g) = try short(g()) catch e; (e isa LoadError && (e = e.error); e isa TypeError) ? "raises" : "?" * string(typeof(e)) end
fresh() = (m = Module(gensym(:case)); Core.eval(m, :(using TraitWorld)); include_string(m, "@trait Q\nstruct HT; x::Int; end"); m)
function probe(c, form)
    M = fresh(); d, b, m = CASES[c]; run(s) = Base.invokelatest(include_string, M, s); r = String[]
    out(s, v) = (print(" ", s, "=", v); flush(stdout); push!(r, v))
    run(d); run(form == "try" ? "f(x::HT) = try; $b; \"made\"; catch; \"raises\"; end" : "f(x::HT) = $b"); x = run("HT(1)")
    print(rpad(c, 14), rpad(form, 6)); flush(stdout)
    w0 = Base.get_world_counter(); f = run("f"); latest() = Base.invokelatest(f, x)
    out("none", call(latest))
    run("@implement Q $m"); out("member", call(latest)); out("oldworld", call(() -> Base.invoke_in_world(w0, f, x)))
    Base.invokelatest(delete_membership, run("Q"), run(m)); out("ended", call(latest))
    out("endednew", call(() -> run("(x -> $b)(HT(1))")))
    run("@implement Q $m"); out("again", call(latest))
    println(r == ["raises", "made", "raises", "raises", "raises", "made"] ? "  right" : "  WRONG")
end
abspath(PROGRAM_FILE) == @__FILE__() && probe(ARGS[1], ARGS[2])
