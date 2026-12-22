# ne8b-review (E-767): a package's declared function whose entry's kept pass has ended and is refused again: a new module calls it
# at an open value and trusts the declaration.     (the environment of table.sh's packages: trusted.sh)
using TraitWorld, RPl, VDcF, RAdd
const B = TraitWorld.Bounds
include_string(Main, "module D\nusing TraitWorld, VDcF, RPl\n@enforce_fully_typed @trait_module\nexport d, d2\nfunction d(x::T)::Int where {T <: Base.Equatable}\n return dec(x)\nend\nend\n")
println("D accepted; VDcF passed: ", B.PASSED[VDcF], "; ended: ", B.why_ended(VDcF))
r = Base.invokelatest(B.check_bounds, VDcF; take = false)
println("a fresh check of VDcF: ", [(v.method.sig, v.verdict) for v in r.verdicts])
println("d(HT(1)): ", try repr(Base.invokelatest(Main.D.d, RPl.HT(1))) catch e; first(sprint(showerror, e), 120) end)
