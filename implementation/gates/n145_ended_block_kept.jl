# Gate (compiler §10.4; finding 364): a top-level block ended and inferred again leaves its first code in the JIT's
# tables, keyed by its CodeInstance's address; the instance must stay rooted, or code made later at the same address runs the
# ended block's. 300 blocks, each with a use that fails (caught) and one that passes, a collection in each: every value right.
#     julia --project=<TraitWorld> n145_ended_block_kept.jl
# project: TraitWorld
using TraitWorld
include(joinpath(@__DIR__, "..", "w352-review", "prog", "pkgs", "RP", "src", "defs.jl"))
wrong = String[]
for k in 1:300
    r = Core.eval(Main, :(let s = 0; for j in 1:3; s += j; end; GC.gc(false); (s, run1(nspf, Val($k)), run1(nspg, Val($k))); end))
    r isa Tuple{Int, String, String} && r[1] == 6 && startswith(r[2], "raised ImplementError") && r[3] == "2" || push!(wrong, string(k, ": ", first(repr(r), 80)))
end
isempty(wrong) || error("n145_ended_block_kept: $(length(wrong)) of 300 blocks wrong; first $(wrong[1])")
println("n145_ended_block_kept: OK")
