# R9 (FT-L; the Opus review of the load cut, §5.1, probe R9; compiler §5.5): an image's own set `AX9` takes the older `Int`; methods at `(Vector{AX9}, …)` met only through `vb9(::Vector{T}, ::T)`'s variable answer at `(Vector{AX9}, Int)`, though the activation leaves that variable replay out (its fast path cleared). As an image and declared in a session (`ftl-load-review/r8.jl`); holds where no call is stale.
(id = "R9", way = "the activation's cut keeps dispatch's fast path (R9)", finding = "FT-L (the review of the load cut, R9)",
 expect = :pass,
 package = raw"""
module MR_PR9
end
""",
 check = (:holds, "let f = include(" * repr(normpath(joinpath(@__DIR__, "..", "..", "ftl", "probes", "image_probe.jl"))) * "); f(\"../../ftl-load-review/r8.jl\", \"R9\", \"image\") == 0 && f(\"../../ftl-load-review/r8.jl\", \"R9\", \"session\") == 0 end"))
