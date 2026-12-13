# The review of the load's cut (julia ftl-load): probes R1 to R5. One mode per fresh process; FTL_CUT sets the cut's
# mask (jl_set_membership_activation_cut) before any package of the probe loads.
#   julia --project=<experiments/implementation> r.jl R1|R2|R2s|R4|R4s|R5|R5s|R6|R6s
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
mode = ARGS[1]
cut = get(ENV, "FTL_CUT", "-")
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
src(p) = joinpath(@__DIR__, "pkgs", p, "src", p * ".jl")
sess(p) = Base.include_string(Main, replace(read(src(p), String), "using Traits, RD" => "using Traits, ..RD",
                                            "using RD" => "using ..RD"), src(p))
bits(m) = Int(m.dispatch_status)
if mode == "R1"            # RB (compiled without RA) loads after RA: RB's edge at g(::RX) is validated
    @eval using RD; @eval using RA; @eval using RB
elseif mode == "R2"        # RB loads before RA: RA's activation must end RB's code
    @eval using RD; @eval using RB; @eval using RA
elseif mode == "R2s"       # the same, declared in the session
    sess("RD"); sess("RB"); sess("RA")
elseif mode == "R4" || mode == "R4s"   # the session redefines RA's method g(::MA) (as Revise does)
    if mode == "R4"; @eval using RD; @eval using RA; else sess("RD"); sess("RA"); end
elseif mode == "R6" || mode == "R6s"   # P6 with the fast path set: a caller at M3{Int}, then g3(::M3{Int})
    if mode == "R6"; @eval using RD; @eval using RA3; else sess("RD"); sess("RA3"); end
elseif mode == "R5" || mode == "R5s"   # the session redefines RA2's method vb(::Vector{AX}, ::Int)
    if mode == "R5"; @eval using RD; @eval using RA2; else sess("RD"); sess("RA2"); end
end
@eval begin
    mg = which(RD.g, Tuple{RD.RX}); mv = which(RD.vb, Tuple{Vector{Int}, Int})
    st = "status g(::RX) $(bits(mg)), vb $(bits(mv))"
    if $mode in ("R1", "R2", "R2s")
        a = RB.useg(RD.RX[RA.MA()]); b = RB.usek(RD.RY[RA.MA()]); c = RD.g(RA.MA())
        println("  $($mode) cut $($cut): useg $a, usek $b, g direct $c; $st")
        println("$($mode) cut $($cut): stale ", (a !== :ma) + (b !== :ma) + (c !== :ma))
    elseif $mode in ("R4", "R4s")
        RD.g(RA.MA())                                   # a cache entry first
        Core.eval(RD, :(g(::$(RA.MA)) = :ma2))
        a = Base.invokelatest(RD.g, RA.MA()); n = Base.invokelatest(() -> length(methods(RD.g)))
        println("  $($mode) cut $($cut): after the redefinition g $a, methods $n; $st")
        println("$($mode) cut $($cut): stale ", (a !== :ma2) + (n != 2))
    elseif $mode in ("R6", "R6s")
        k3(x) = RD.g3(x)
        a = Base.invokelatest(k3, RA3.M3{Int}()); st3 = Int(which(RD.g3, Tuple{RD.RX3}).dispatch_status)
        Core.eval(RD, :(g3(::$(RA3.M3{Int})) = :m3int))
        b = Base.invokelatest(k3, RA3.M3{Int}()); c = Base.invokelatest(RD.g3, RA3.M3{Int}())
        println("  $($mode) cut $($cut): before $a, after the method: k3 $b, g3 direct $c; status g3(::RX3) $st3")
        println("$($mode) cut $($cut): stale ", (a !== :m3) + (b !== :m3int) + (c !== :m3int))
    else
        v = RA2.AX[1]; RD.vb(v, 2)
        Core.eval(RD, :(vb(::Vector{$(RA2.AX)}, ::Int) = :own2))
        a = Base.invokelatest(RD.vb, v, 2); n = Base.invokelatest(() -> length(methods(RD.vb)))
        println("  $($mode) cut $($cut): after the redefinition vb $a, methods $n; $st")
        println("$($mode) cut $($cut): stale ", (a !== :own2) + (n != 2))
    end
end
