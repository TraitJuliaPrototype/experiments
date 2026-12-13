# P4 (FT-L, the load's cut; gate n76's case across an image boundary): code compiled before GP4 stores GD.V4() and
# GD.W4() into a Vector{GD.X4} (no conversion before) and calls a generic method whose array binds the variable (the
# fallback before). After GP4 loads, V4 and W4 are under X4 through GP4's Y4: each call must take the membership.
#   julia --project=<experiments/implementation> p4.jl image|session      prints "P4 <mode>: stale <n>"
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits, GD
store(x) = (a = Vector{GD.X4}(undef, 1); a[1] = x; a[1])
gen(a::Vector{T}, x::T) where {T} = :generic
gen(a::Vector, x) = :fallback
call_gen(x) = gen(Vector{GD.X4}(undef, 0), x)
for x in (GD.V4(), GD.W4())
    @assert (try store(x); false; catch; true; end)
    @assert call_gen(x) === :fallback
end
mode = ARGS[1]
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))   # ftl-load only
mode == "image" ? (@eval using GP4) : (@eval include(joinpath(@__DIR__, "pkgs", "GP4", "src", "GP4.jl")))
@eval begin
    st(i) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), i))
    nstale = 0
    for x in (GD.V4(), GD.W4())
        s = try store(x) === x catch; false end
        g = call_gen(x)
        global nstale += !s + (g !== :generic)
        println("  ", rpad(string(typeof(x)), 10), " isa X4: ", x isa GD.X4, "  store: ", s, "  gen: ", g, (!s || g !== :generic) ? "   STALE" : "")
    end
    println("P4 ", $mode, ": replays ", st(1), "; variable cut at the image's sets ", st(11), ", repeats ", st(12), "; stale ", nstale)
end
