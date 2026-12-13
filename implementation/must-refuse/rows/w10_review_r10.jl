# R10 (FT-L; the Opus review of the load cut, §5.1, probe R10; compiler §5.5): an image's own `Ma` joins an older set
# `RXa`; its `ga(::Ma, ::Any)` and the older `ga(::RXa, ::Int)` are ambiguous at `(Ma, Int)`, though the activation
# leaves the membership out (its fast paths cleared). As an image and declared in a session (`ftl-load-review/r8.jl`);
# holds where both raise the ambiguity.
(id = "R10", way = "the activation's cut keeps an ambiguity the membership makes (R10)", finding = "FT-L (the review of the load cut, R10)",
 expect = :pass,
 package = raw"""
module MR_PR10
end
""",
 check = (:holds, "let f = include(" * repr(normpath(joinpath(@__DIR__, "..", "..", "ftl", "probes", "image_probe.jl"))) * "); all(m -> occursin(\"answer ambiguous\", f(\"../../ftl-load-review/r8.jl\", \"R10\", m; raw = true)), (\"image\", \"session\")) end"))
