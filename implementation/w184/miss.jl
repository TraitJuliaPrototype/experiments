# W-184 (compiler C-39): what a split table's miss costs beyond the member's own method. A trait with 64
# members; each member's `area` is compiled first by a direct call, then `total` over boxes meets the table:
# each type's first call misses and makes the target's pointer (`_split_pointer`, the `:caller_world` thunk).
#     julia --project=TraitWorld experiments/implementation/w184/miss.jl
using TraitWorld
module M
using TraitWorld
@trait Shape begin
    area(s::Shape)::Float64
end
for k in 1:64
    T = Symbol(:H, k)
    @eval struct $T; a::Float64; end
    @eval area(s::$T) = $(Float64(k)) * s.a
    @eval @implement Shape $T
end
total(v::Vector{Dynamic{Shape}}) = (s = 0.0; for d in v; s += area(d); end; s)
end
vals = [getfield(M, Symbol(:H, k))(1.0) for k in 1:64]
foreach(x -> M.area(x), vals)                        # each member's own method, compiled
boxes = Dynamic{M.Shape}[Dynamic{M.Shape}(x) for x in vals]
M.total(boxes[1:4])                                  # `total` compiled, the split's branches met
Base.cumulative_compile_timing(true)
c0 = Base.cumulative_compile_time_ns()[1]
t1 = @elapsed M.total(boxes)
c1 = Base.cumulative_compile_time_ns()[1]
t2 = @elapsed M.total(boxes)
println("first call over 64 types: ", round(t1 * 1e3, digits = 2), " ms (compile ", round((c1 - c0) / 1e6, digits = 2),
        " ms); again ", round(t2 * 1e6, digits = 1), " µs; per type at the miss ", round((t1 - t2) / 60 * 1e3, digits = 3), " ms")
