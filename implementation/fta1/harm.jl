# FT-A1: of the fast paths the switch leaves set and the walk in full clears (statecmp.jl's list), those that are wrong after
# the load: the method's own signature has more than one match (asked with the lookup's fast stop off). The same for every
# method whose fast path is set, with `all` in place of the list.
#     JULIA_MEMBERSHIP_MOVE1=11 julia --project=<env> harm.jl <list | all> [late <csv>] <package> […]
list = popfirst!(ARGS)
if !isempty(ARGS) && ARGS[1] == "late"
    popfirst!(ARGS); csv = popfirst!(ARGS)
    @eval using CSV, DataFrames
end
for p in ARGS; Core.eval(Main, :(using $(Symbol(p)))); end
key(m::Method) = string(m.module, ".", m.name, " ", m.sig)
want = list == "all" ? nothing :
    Set(String(strip(l[length("  stale fast path: ")+1:end])) for l in eachline(list) if startswith(l, "  stale fast path: "))
ccall(:jl_set_dispatch_fast_stop, Cint, (Cint,), 0)
w = Base.get_world_counter(); nh = 0; n = 0
Base.visit(Core.methodtable) do m
    m isa Method || return
    (m.dispatch_status & 0x2) == 0 && return
    want === nothing || key(m) in want || return
    global n += 1
    ms = Base._methods_by_ftype(m.sig, -1, w)
    k = ms === nothing ? -1 : length(ms)
    if k != 1
        global nh += 1
        nh <= 20 && println("  wrong fast path ($k matches): ", key(m))
    end
end
ccall(:jl_set_dispatch_fast_stop, Cint, (Cint,), 1)
println("harm: ", want === nothing ? "every fast path set" : "listed $(length(want))", ", asked ", n, ", wrong ", nh)
