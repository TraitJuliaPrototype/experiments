# R8 (FT-L; the Opus review of the load cut, §5.1, probe R8; compiler §5.5): an image's own `M8{T}` joins an older set `RX8` with two methods of its own; a call at `M8{Float64}` selects `g8(::M8)`, not the set's method, though the activation leaves the membership out (its fast paths cleared). As an image and declared in a session (`ftl-load-review/r8.jl`); holds where no call is stale.
(id = "R8", way = "the activation's cut keeps dispatch's fast path (R8)", finding = "FT-L (the review of the load cut, R8)",
 expect = :pass,
 package = raw"""
module MR_PR8
end
""",
 check = (:holds, "let f = include(" * repr(normpath(joinpath(@__DIR__, "..", "..", "ftl", "probes", "image_probe.jl"))) * "); f(\"../../ftl-load-review/r8.jl\", \"R8\", \"image\") == 0 && f(\"../../ftl-load-review/r8.jl\", \"R8\", \"session\") == 0 end"))
