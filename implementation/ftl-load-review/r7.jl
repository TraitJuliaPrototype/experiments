# The review, R7: a fast path the activation leaves set, read by a later insertion and then by an image's validation.
#   RD, RA3 load (RA3's M3 joins RD's RX3; part 4 leaves the walk out, so g3(::RX3) keeps METHOD_SIG_LATEST_ONLY);
#   the session adds g3(::M3{Int}) (its search for the methods it shadows may stop at g3(::RX3));
#   RC (compiled without that method, its useg3 selecting g3(::M3) at M3{Int}) loads and is validated.
#   julia --project=<experiments/implementation> r7.jl image|session      FTL_CUT as in r.jl
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
mode = ARGS[1]; cut = get(ENV, "FTL_CUT", "-")
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
src(p) = joinpath(@__DIR__, "pkgs", p, "src", p * ".jl")
sess(p) = Base.include_string(Main, replace(read(src(p), String), "using Traits, RD" => "using Traits, ..RD"), src(p))
if mode == "image"; @eval using RD; @eval using RA3; else sess("RD"); sess("RA3"); end
@eval begin
    inlist(m2, m1) = any(i -> isassigned(m1.interferences, i) && m1.interferences[i] === m2, 1:length(m1.interferences))
    mx = which(RD.g3, Tuple{RD.RX3}); mm = which(RD.g3, Tuple{RA3.M3})
    s0 = "before: g3(::RX3) $(Int(mx.dispatch_status)), g3(::M3) $(Int(mm.dispatch_status))"
    Core.eval(RD, :(g3(::$(RA3.M3{Int})) = :m3int))
    mn = Base.invokelatest(which, RD.g3, Tuple{RA3.M3{Int}})
    s1 = "after g3(::M3{Int}): g3(::M3) $(Int(mm.dispatch_status)), new in g3(::M3)'s list $(inlist(mn, mm))"
end
if mode == "image"
    @eval using RC
    @eval a = RC.useg3()
else
    @eval module RC2; using ..RD, ..RA3; useg3() = RD.g3(RA3.M3{Int}()); end
    @eval a = RC2.useg3()
end
println("  R7 $mode cut $cut: $s0; $s1; RC.useg3() $a")
println("R7 $mode cut $cut: stale ", Int(a !== :m3int))
