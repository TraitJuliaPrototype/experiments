# W2 (FT-L; the review of 2026-12-13, hole B, probe P3; compiler §5.5): 40 patterns bounded by an image's set S, members
# of S, and `Int` in S. `Int`'s walk reaches every `B_k{Int}` through the patterns bounded by S, however many there are.
# Code compiled at each before the image loads selects the method at S after. Run in a fresh process, the probe's
# packages loaded as images (`ftl/probes/p3.jl`), and declared in a session with the patterns first (the declaration's
# walk); holds where no call is stale in either.
(id = "W2", way = "the activation: 40 patterns bounded by a set, a member walked through each", finding = "FT-L (hole B)",
 expect = :pass,
 package = raw"""
module MR_PW2
end
""",
 check = (:holds, "let f = include(" * repr(normpath(joinpath(@__DIR__, "..", "..", "ftl", "probes", "image_probe.jl"))) *
                  "); f(\"p3.jl\", \"image\") == 0 && f(\"p3.jl\", \"session\"; env = Dict(\"GP3_ORDER\" => \"patterns-first\")) == 0 end"))
