# R11 (FT-L; the Opus review of the load cut, §5.4, probe R11; compiler §5.5, C-186 until fixed): a dispatch cache entry
# at `Tuple{gn, RXn}` (a call compiled without specializing), made before an image's `Mn` joins `RXn` with its own
# `gn(::Mn)`; the call at `Mn` then selects `gn(::Mn)`. As an image and declared in a session
# (`ftl-load-review/r11.jl`); holds where no call is stale.
(id = "R11", way = "a membership lowers a cache entry at the set the member's own method now meets (R11)", finding = "FT-L (the review of the load cut, R11)",
 expect = :pass,
 package = raw"""
module MR_PR11
end
""",
 check = (:holds, "let f = include(" * repr(normpath(joinpath(@__DIR__, "..", "..", "ftl", "probes", "image_probe.jl"))) * "); f(\"../../ftl-load-review/r11.jl\", \"image\") == 0 && f(\"../../ftl-load-review/r11.jl\", \"session\") == 0 end"))
