# P2: GP2's own membership S in GD.X is left out at activation; its member T and GR2's Int are walked. GQ (a method
# at X) is loaded in a given order relative to GP2 and GR2. Every answer should be :q.
#   julia --project=.. p2.jl QPR|PQR|PRQ
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, GD
c(x) = GD.f(x)
@assert c(1) === :any
order = ARGS[1]
for ch in order
    ch == 'Q' && @eval using GQ
    ch == 'P' && @eval using GP2
    ch == 'R' && @eval using GR2
    @eval c(1)   # compile/call between loads
end
@eval begin
    r = [("c(1)", c(1)), ("hp(T())", GP2.hp(GP2.T())), ("hh(H(T()))", GP2.hh(GP2.H(GP2.T()))), ("hh(H(1))", GP2.hh(GP2.H(1)))]
    println("P2 ", $order, ": ", join(["$a = $b" for (a, b) in r], ", "), "; activation skips = ",
            Int(ccall(:jl_membership_stat, Csize_t, (Cint,), 7)), all(x -> x[2] === :q, r) ? "  OK" : "  STALE")
end
