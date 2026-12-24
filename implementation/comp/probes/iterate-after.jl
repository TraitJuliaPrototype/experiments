using TraitWorld, RingBuffers, Uncertain
R = RingBuffer{Measurement{Float64}}
q(s) = println(s, "\t", Base.return_types(iterate, Tuple{R}), "\t", Base.return_types(iterate, Tuple{R,Int}))
mode = ARGS[1]
if mode == "check"            # after a check of a module of the session that reads the type
    @eval module P
    using TraitWorld, RingBuffers, Uncertain
    @warn_not_fully_typed @trait_module
    export f1
    f1(xs::Vector{Measurement{Float64}}) = rolling(weightedmean, xs, 3)
    end
    check_bounds(P); q("after check"); q("again")
elseif mode == "load"         # Lab's source in the session
    try include(joinpath(@__DIR__, "../typed/Lab/src/Lab.jl")); println("Lab loads") catch e; println(first(sprint(showerror, e), 500)) end
    q("after Lab")
elseif mode == "report"
    include(joinpath(@__DIR__, "../typed/Lab/src/Lab.jl"))
    try print(first(Lab.report(Lab.TEXT), 100)) catch e; println(first(sprint(showerror, e), 700)) end
    q("after report")
end
if mode == "groupby"
    include(joinpath(@__DIR__, "../typed/Lab/src/Lab.jl"))
    rs, fs = Lab.readall(Lab.TEXT); q("after readall")
    b = Lab.groupby(r -> r.station, rs); q("after groupby")
    ts = map(r -> r.temperature, rs); Lab.weightedmean(ts); q("after weightedmean")
    Lab.mean(ts); q("after mean"); Lab.std(ts); q("after std"); Lab.median(ts); q("after median")
    d = Lab.mapvalues(Lab.summarize, b); q("after mapvalues")
end
