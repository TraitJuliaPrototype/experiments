# W1 (FT-L; the review of 2026-12-13, hole A, probe P1; compiler §5.5): a pattern bounded by an image's set S covers its
# bottom instance (`Vector{Union{}}`, `Tag{Union{}}`) and the pattern at it (`Vector{Vector{Union{}}}`), types older than
# the image. Code compiled at each before the image loads selects the method at S after. Run in a fresh process, the
# probe's packages loaded as images (`ftl/probes/p1.jl`); holds where no call is stale.
(id = "W1", way = "the activation: a pattern's bottom instance, compiled before the image", finding = "FT-L (hole A)",
 expect = :pass,
 package = raw"""
module MR_PW1
end
""",
 check = (:holds, "include(" * repr(normpath(joinpath(@__DIR__, "..", "..", "ftl", "probes", "image_probe.jl"))) * ")(\"p1.jl\", \"image\") == 0"))
