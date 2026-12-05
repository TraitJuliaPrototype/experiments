# Gate for the store across sessions (facts §12, compiler §9; W-178): a root a session compiled at run time, deep G2
# and named by `precompile`, is in a list at exit; the writer compiles the list into an image; a second session
# loads it after the packages and compiles none of that code, and computes the same result.
include(joinpath(@__DIR__, "store", "setup.jl"))
code = "using StoreA, StoreB; print(StoreA.total([StoreB.P(1.0), StoreB.P(2.0)]))"
ok, out, err = session(code)
@assert ok && out == "6.0" "first session: $out $err"
ok, _, err = waitstore()
@assert ok "the writer: $err"
log = writerlog()
@assert occursin("image written", log) "the writer's log: $log"
ok, out, err = session(code; trace = true)
@assert ok && out == "6.0" "second session: $out $err"
@assert !occursin("StoreA.total", err) "the second session compiled the stored root again:\n$err"
ok, out, err = session("using StoreA, StoreB; Base.SessionStore.info()")
@assert ok && occursin("StoreA, StoreB", out) && occursin("(loaded)", out) "info: $out $err"
println("n61_store_roundtrip: OK")
