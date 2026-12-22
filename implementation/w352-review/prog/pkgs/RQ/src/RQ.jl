# w352-review: compiled blocks in a module's body, run while the package precompiles; the results stay in the image
module RQ
using RP: RP, run0, run1, nspf, nspg, constg, ub, FW, GW, nsp
const LOG = String[]
for i in 1:1; push!(LOG, run1(nspf, 3)); end                # FW{Int64}: the first use, in a compiled block of the body
for i in 1:1; push!(LOG, run0(constg), run1(ub, 3)); end
for i in 1:1; push!(LOG, run1(nspg, 3)); end
include("inc.jl")
f8(n) = nsp(FW(n))
precompile(f8, (UInt8,))                                    # a compile with no run
f8g(n) = nsp(GW(n))
precompile(f8g, (UInt8,))
end
