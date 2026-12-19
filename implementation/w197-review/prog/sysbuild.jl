# w197-review: run in a process that writes a system image (`--output-ji`, `--output-incremental=no`): the library loaded
# from its package image, a pattern's member used at the top level (in the fix, its check runs in this process), and the
# library's state printed (`sysimg: …` lines). The image is then started (sysafter.jl).
using TraitWorld
@trait Shape begin
    area(x::Shape)::Float64
end
struct Sq{T}; s::T; end
area(q::Sq) = Float64(q.s)^2
@implement Shape Sq{T} where {T}
twice(x::Shape) = 2 * area(x)
hs(xs...) = (Core.println(Core.stderr, "sysimg: build process: ", xs...); nothing)
hs("__init__ ran: ", any(f -> f === TraitWorld._check_at_load!, Base.package_callbacks))
hs("twice(Sq(2)): ", try string(twice(Sq(2))) catch e; "raised " * string(typeof(e)) end)
hs("kept answers: ", length(TraitWorld._CHECKED), "; at Shape: ",
   join([string(k[1], "=", v === nothing ? "passed" : "failed") for (k, v) in TraitWorld._CHECKED if k isa Tuple && k[2] === Shape], " "))
hs("cursor ", TraitWorld._ENTRY_CURSOR[], " of ", Int(ccall(:jl_activated_memberships_count, Csize_t, ())))
