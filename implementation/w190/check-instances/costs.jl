# E-559 (b) to (d) (W-190): on TraitTables with TraitCSV.
# (b) per checked call, the time to make a check instance afresh (the serving instance found in the cache, the
#     CodeInstance made and its backedges stored) against plain `infer_return_type` (what the check did before);
# (c) the check instances an unrelated load ends (Distributions, after the ports), the library's hook off;
# (d) the check instances the images brought.
using TraitWorld, TraitTables, TraitCSV
const TW = TraitWorld
TW._sync_image_records!()
loaded = TW._CHECK_MADE_AGAIN[]
recs = [r for l in TW._CHECKED_LISTS for r in l if r isa TW._CheckedResult]
w = Base.get_world_counter()
inst = [TW._valid_check_instance(r.sig, w) for r in recs]
println("(d) checked calls ", length(recs), "; with a valid check instance after the load ", count(!isnothing, inst),
        "; made again at the load ", loaded)
# (b): each measured once warm, three rounds, the median per call summed
function timeit(f)
    ts = Float64[]
    for _ in 1:3
        t = time_ns(); f(); push!(ts, (time_ns() - t) / 1e6)
    end
    sort!(ts)[2]
end
fresh(r) = (TW._make_check_ci(TW._anchor_mi(r.sig), Core.svec(r.sig, Core.methodtable), Union{}, Any, Base.get_world_counter()); nothing)
tc = 0.0; tp = 0.0
for r in recs
    sig = r.sig::DataType
    global tc += timeit(() -> TW._check_instance(sig, Base.get_world_counter()))     # found: the cost of the lookup
    global tp += timeit(() -> Base.infer_return_type(r.op.f, Tuple{sig.parameters[2:end]...}))
end
println("(b) over ", length(recs), " calls: check instance found ", round(tc, digits = 2), " ms; plain infer_return_type ",
        round(tp, digits = 2), " ms")
# the first making in this session of a call's check instance, on calls the session has none for (the anchor form)
t = time_ns(); for r in recs; fresh(r); end
println("(b) making ", length(recs), " check instances (CodeInstance, backedges, cache): ", round((time_ns() - t) / 1e6, digits = 2), " ms")
# (c)
ccall(:jl_set_check_ended_hook, Cvoid, (Any,), nothing)
filter!(f -> f !== TW._check_at_load!, Base.package_callbacks)
ccall(:jl_take_check_endings, Any, ())
t = time_ns(); @eval using Distributions; tl = (time_ns() - t) / 1e6
l = ccall(:jl_take_check_endings, Any, ())
n = l isa Vector ? length(l) ÷ 3 : 0
w = Base.get_world_counter()
println("(c) `using Distributions` after the ports (", round(tl, digits = 1), " ms): check instances ended ", n,
        "; records without a valid instance now ", count(r -> TW._valid_check_instance(r.sig, w) === nothing, recs))
