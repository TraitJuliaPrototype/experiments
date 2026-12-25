# Gate (stage decl, E-985, finding 811; traits §10.4): a stream's properties at an `io::IO`, `haskey(io, :k)` and `get(io, :compact, false)`, by Base's
# declarations: the build states none of its own. A property of another type than the reader's default raises, it is never read as one.
# (../decl/declared.jl, O.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n291_io_properties.jl
using TraitWorld
include("../decl/pairs.jl")
module M
using TraitWorld
@enforce_fully_typed @trait_module
export compact
compact(io::IO)::Int = get(io, :compact, false) ? 1 : 2
end
TraitWorld._build_base()
mine(f) = [e for e in (isdefined(typeof(f).name, :declared) ? typeof(f).name.declared : []) if e[4] !== Base || e[5] === :build_io]
for f in (get, haskey); isempty(mine(f)) || (println("FAIL the build declares ", f, ": ", mine(f)); exit(1)); end
r = try M.compact(IOContext(stdout, :compact => "yes")) catch e; e end
r isa TypeError || (println("FAIL a property of another type: ", r); exit(1))
pairs_gate("n291_io_properties", r"^O:")
