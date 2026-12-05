# Gate for the store across sessions (facts §12; W-178): a stored entry rests on facts; a stakeholder's change made by a
# pirate (StoreC's `weight(::StoreB.P)`, loaded after the entry, or with it) wins at a fact the entry's code rests on.
# The session computes the new method's result: Julia's validation refuses, or a backedge ends, the stored code.
include(joinpath(@__DIR__, "store", "setup.jl"))
code = "using StoreA, StoreB; print(StoreA.total([StoreB.P(1.0), StoreB.P(2.0)]))"
ok, out, err = session(code)
@assert ok && out == "6.0" "first session: $out $err"
ok, _, err = waitstore()
@assert ok && occursin("image written", writerlog()) "the writer: $err $(writerlog())"
# the change loaded after the entry
ok, out, err = session("using StoreA, StoreB; using StoreC; print(StoreA.total([StoreB.P(1.0), StoreB.P(2.0)]))"; store = "1")
@assert ok && out == "9.0" "with StoreC after the entry: $out $err"
# the change loaded before the entry's last package
ok, out, err = session("using StoreA, StoreC, StoreB; print(StoreA.total([StoreB.P(1.0), StoreB.P(2.0)]))"; store = "1")
@assert ok && out == "9.0" "with StoreC first: $out $err"
# a method defined at the prompt, after the entry, that wins at the same fact
ok, out, err = session("using StoreA, StoreB; StoreA.weight(::StoreB.P) = 5.0; print(StoreA.total([StoreB.P(1.0), StoreB.P(2.0)]))")
@assert ok && out == "15.0" "a method at the prompt: $out $err"
println("n62_store_refuses: OK")
