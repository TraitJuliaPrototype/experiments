# open issue 322: what the first check of a session compiles, and how much of it is code of the library's image or of Julia's that was ended.
# julia --project=<work> load322.jl <package> <module>       (engine on: the bounds check; off: the present one)
using TraitWorld, InteractiveUtils
@eval using $(Symbol(ARGS[1]))
const M = getglobal(getglobal(Main, Symbol(ARGS[1])), Symbol(ARGS[2]))
const on = TraitWorld._BOUNDS_COMPILED
f = tempname()
t = open(f, "w") do io
    redirect_stderr(() -> (@timed @trace_compile(on ? TraitWorld.Bounds.check_bounds(M) : TraitWorld.check_fully_typed(M; own = true))), io)
end
ls = filter(l -> occursin("precompile(", l), readlines(f))
ms(l) = (m = match(r"#=\s*([0-9.]+)\s*ms", l); m === nothing ? 0.0 : parse(Float64, m.captures[1]))
re = filter(l -> occursin("# recompile", l), ls); cc = filter(l -> occursin(r"typeof\((Base\.)?Compiler\.", l), ls)
r(x) = round(x; digits = 2)
println("first check of $(ARGS[2]) ($(on ? "engine" : "present")): $(r(t.time)) s, compiling $(r(t.compile_time)) s, of it again $(r(t.recompile_time)) s; ",
        "statements $(length(ls)), marked again $(length(re)) ($(r(sum(ms, re; init = 0.0) / 1000)) s); Julia's compiler's functions $(length(cc)) ($(r(sum(ms, cc; init = 0.0) / 1000)) s)")
for l in first(sort(ls; by = l -> -ms(l)), 12); println("    ", first(l, 230)); end
