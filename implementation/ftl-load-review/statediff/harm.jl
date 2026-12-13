# statediff: of the methods whose fast path the cut leaves set (compare.jl's list), those whose fast path is wrong:
# in the loaded world with the walk in full (FTL_CUT=0), dispatch at the method's own signature returns more than the
# method itself (Compiler/src/reinfer.jl: METHOD_SIG_LATEST_ONLY "would be returned as the only result").
#   FTL_CUT=0 julia --project=<env> harm.jl <list> <package> [...]
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
list = popfirst!(ARGS)
for p in ARGS; Core.eval(Main, :(using $(Symbol(p)))); end
key(m::Method) = string(m.module, ".", m.name, " ", m.sig)
want = Set(String(strip(l[length("  stale fast path: ")+1:end])) for l in eachline(list) if startswith(l, "  stale fast path: "))
w = Base.get_world_counter(); nh = 0; n = 0
Base.visit(Core.methodtable) do m
    m isa Method || return
    key(m) in want || return
    global n += 1
    ms = Base._methods_by_ftype(m.sig, -1, w)
    k = ms === nothing ? -1 : length(ms)
    if k != 1
        global nh += 1
        println("  wrong fast path ($k matches): ", key(m), "  —  ", ms === nothing ? "" : join([string(x.method.module, ".", x.method.sig) for x in ms if x.method !== m], "; "))
    end
end
println("listed ", length(want), ", found ", n, "; fast path wrong (more than one match at its own signature): ", nh)
