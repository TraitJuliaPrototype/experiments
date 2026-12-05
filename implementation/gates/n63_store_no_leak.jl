# Gate for the store across sessions (W-178; the review's finding 1): no entry loads where an image is written. With an
# entry on disk for StoreA and StoreB, StoreD (which requires both) precompiles under `all` with the store on; its
# image names no `__SessionStore_` module, and it loads in a session with the store off.
include(joinpath(@__DIR__, "store", "setup.jl"))
ok, out, err = session("using StoreA, StoreB; print(StoreA.total([StoreB.P(1.0)]))")
@assert ok "first session: $err"
ok, _, err = waitstore()
@assert ok && occursin("image written", writerlog()) "the writer: $err $(writerlog())"
ok, out, err = session("""
    using StoreD, StoreB
    id = Base.PkgId(Base.UUID("$(uuidof("StoreD"))"), "StoreD")
    for f in Base.find_all_in_cache_path(id)
        io = open(f); Base.isvalid_cache_header(io)
        names = [k.name for (k, _) in Base.parse_cache_header(io, f)[3]]; close(io)
        any(startswith("__SessionStore_"), names) && error("StoreD's image requires a store module: ", names)
    end
    print(StoreD.f([StoreB.P(1.0)]))""")
@assert ok && out == "3.0" "StoreD: $out $err"
ok, out, err = session("using StoreD, StoreB; print(StoreD.f([StoreB.P(2.0)]))"; store = "0")
@assert ok && out == "5.0" "StoreD with the store off: $out $err"
println("n63_store_no_leak: OK")
