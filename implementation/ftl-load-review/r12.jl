# The review, R12: the fast paths of two older methods after an image's memberships make them meet.
#   julia --project=<experiments/implementation> r12.jl image|session      FTL_CUT as in r.jl
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
mode = ARGS[1]; cut = get(ENV, "FTL_CUT", "-")
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
src(p) = joinpath(@__DIR__, "pkgs", p, "src", p * ".jl")
sess(p) = Base.include_string(Main, replace(read(src(p), String), "using Traits, RD" => "using Traits, ..RD"), src(p))
mode == "image" ? (@eval using RD) : sess("RD")
@eval s0 = (Int(which(RD.h2, Tuple{RD.RP}).dispatch_status), Int(which(RD.h2, Tuple{RD.RQ}).dispatch_status), Int(which(RD.h3, Tuple{RD.RP3}).dispatch_status))
mode == "image" ? (@eval using RA12) : sess("RA12")
@eval begin
    s1 = (Int(which(RD.h2, Tuple{RD.RP}).dispatch_status), Int(which(RD.h2, Tuple{RD.RQ}).dispatch_status), Int(which(RD.h3, Tuple{RD.RP3}).dispatch_status))
    a = try Base.invokelatest(RD.h2, RA12.Mpq()) catch e; e isa MethodError ? :ambiguous : typeof(e) end
    b = Base.invokelatest(RD.h3, RA12.Mx())
    println("  R12 $($mode) cut $($cut): fast paths h2(::RP), h2(::RQ), h3(::RP3) before $s0, after $s1; h2(Mpq()) $a; h3(Mx()) $b")
    println("R12 $($mode) cut $($cut): h2 $a, h3 $b")
end
