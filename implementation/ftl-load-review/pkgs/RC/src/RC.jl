# RC (R7): compiled with RD and RA3 only; a call of g3 at M3{Int}, which selects g3(::M3) there.
module RC
using RD, RA3
useg3() = RD.g3(RA3.M3{Int}())
precompile(useg3, ())
end
