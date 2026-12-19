# fc1-review p15 (E-613, the addendum): the same member (two returns, "one" outside `write(io::IO, ::UInt8)::Int`) reached
# through a value typed `IO` in a session's fully typed code: the split's last branch (the table's pointer) or a case.
#     julia --project=<TraitWorld> p15_session_split.jl
using TraitWorld
const CC = Base.Compiler
println("# p15: julia ", Base.GIT_VERSION_INFO.commit_short)
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x
eval(Base.pushmeta!(:(fw2(v::Vector{IO}, b::UInt8) = write(v[1], b)), :fully_typed_warn))
v = IO[S(7)]
r = try Base.invokelatest(fw2, v, 0x02) catch e; e end
println("fw2(IO[S(7)], 0x02): ", repr(r), " :: ", typeof(r)); flush(stdout)
r = try Base.invokelatest(fw2, v, 0x01) catch e; e end
println("fw2(IO[S(7)], 0x01): ", typeof(r), " ", r isa Exception ? first(sprint(showerror, r), 200) : repr(r)); flush(stdout)
println("p15: done")
