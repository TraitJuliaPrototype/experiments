# Gate for the store across sessions (W-178): with JULIA_SESSION_STORE=0 a session under `all` records nothing,
# writes nothing and starts no writer.
include(joinpath(@__DIR__, "store", "setup.jl"))
ok, out, err = session("using StoreA, StoreB; print(StoreA.total([StoreB.P(1.0)]))"; store = "0")
@assert ok && out == "2.0" "session: $out $err"
@assert !isdir(storedir()) || isempty(readdir(storedir())) "the store was written: $(readdir(storedir()))"
println("n64_store_off: OK")
