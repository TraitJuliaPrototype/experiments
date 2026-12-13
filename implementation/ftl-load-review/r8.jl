# The review, R8 (part 4) and R9 (part 2): dispatch reads the fast path METHOD_SIG_LATEST_ONLY (ml_matches_visitor:
# a method that is the only one at a signature the query is under ends the search with it alone). A walk the cut
# leaves out leaves the fast path set on the set's method (R8: g8(::RX8)) or on a method whose variable another
# argument binds (R9: vb9); the member's own method, met only through the membership, is then dropped.
#   julia --project=<experiments/implementation> r8.jl R8|R9|R10 image|session      FTL_CUT as in r.jl
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
probe, mode = ARGS[1], ARGS[2]; cut = get(ENV, "FTL_CUT", "-")
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
src(p) = joinpath(@__DIR__, "pkgs", p, "src", p * ".jl")
sess(p) = Base.include_string(Main, replace(read(src(p), String), "using Traits, RD" => "using Traits, ..RD"), src(p))
pk = probe == "R8" ? "RA8" : probe == "R9" ? "RA9" : "RAa"
if mode == "image"; @eval using RD; @eval using $(Symbol(pk)); else sess("RD"); sess(pk); end
if probe == "R10"
    @eval begin
        sa = Int(which(RD.ga, Tuple{RD.RXa, Int}).dispatch_status); so = Int(which(RD.ga, Tuple{RAa.Ma, Any}).dispatch_status)
        r = try Base.invokelatest(RD.ga, RAa.Ma(), 1) catch e; e isa MethodError ? :ambiguous : typeof(e) end
        ms = Base._methods_by_ftype(Tuple{typeof(RD.ga), RAa.Ma, Int}, -1, Base.get_world_counter())
        println("  R10 $($mode) cut $($cut): fast paths ga(::RXa,::Int) $sa, ga(::Ma,::Any) $so; matches $(ms === nothing ? -1 : length(ms)); call $r")
        println("R10 $($mode) cut $($cut): answer $r")
    end
    exit()
end
if probe == "R8"
    @eval begin
        f, x, want, setm = RD.g8, RA8.M8{Float64}(), :m8, which(RD.g8, Tuple{RD.RX8})
        args = (x,)
    end
else
    @eval begin
        f, want, setm = RD.vb9, :u, which(RD.vb9, Tuple{Vector{Int}, Int})
        args = (RA9.AX9[1], 2)
    end
end
@eval begin
    st = Int(setm.dispatch_status)
    tt = Tuple{typeof(f), map(typeof, args)...}
    ms = Base._methods_by_ftype(tt, -1, Base.get_world_counter())
    nm = ms === nothing ? -1 : length(ms)
    a = Base.invokelatest(f, args...)                    # the run-time lookup
    w = which(f, Base.tuple_type_tail(tt)).sig           # which
    kk(xs...) = f(xs...)                                 # a caller compiled now (inference's lookup)
    b = Base.invokelatest(kk, args...)
    println("  $($probe) $($mode) cut $($cut): fast path of the set's method $st; matches $nm; call $a; which $w; compiled caller $b")
    println("$($probe) $($mode) cut $($cut): stale ", (a !== want) + (b !== want))
end
