# w352b-review (E-812), one task: what a check run on a task that did not ask for it leaves there. Reflection notes a failing
# (or passing) member; then a plain constant's code runs, which answers the note. Looked at: errno, the exception being
# handled, the random stream, the task's world, the output. Control: the same with no note. `surface.jl <note|none>`
using RP, Random
using RP: FW, GW, nsp
@noinline cst(v::Val{k}) where {k} = nsp(FW(v))
@noinline cgood(v::Val{k}) where {k} = nsp(GW(v))
@noinline c1() = 11; @noinline c2() = 12; @noinline c3() = 13; @noinline c4() = 14
@noinline fr(::Val{k}) where {k} = Ref(k)[] + 1          # not a constant's code: its first run compiles
const F = Any[c1, c2, c3, c4]
const note = ARGS[1] == "note"
mk(k) = note && (Base.return_types(cst, (Val{k},)); Base.return_types(cgood, (Val{k},)); nothing)
const asked = Ref(0); const orig = RP.TraitWorld._member_hook
hook(@nospecialize(T), @nospecialize(X)) = (asked[] += 1; orig(T, X))
hook(GW{Int}, RP.Grow); ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
function errnos(k, @nospecialize(f), a...)
    mk(k); p = asked[]
    Libc.errno(77); f(a...); e = Libc.errno()
    return (asked[] - p, e)
end
function handled(k, @nospecialize(f))
    try; error("mine"); catch
        p = (mk(k); asked[]); f(); p = asked[] - p; s = current_exceptions()
        return (p, length(s), sprint(showerror, s[end].exception))
    end
end
stream(k, @nospecialize(f)) = (mk(k); Random.seed!(1); p = asked[]; f(); (asked[] - p, rand(UInt16)))
mk(100); mk(101); errnos(0, F[1]); errnos(0, F[1]); handled(1, F[2]); stream(2, F[3]); Libc.errno(0)      # (compiled)
println("surface: ", ARGS[1], ": errno 77 around a constant's code: (checks run meanwhile, errno) ", errnos(10, F[1]), ", again ", errnos(11, F[2]), "; around a first run ", errnos(12, fr, Val(12)), ", ", errnos(13, fr, Val(13)))
println("surface: ", ARGS[1], ": the exceptions being handled (checks, count, last) ", handled(20, F[3]), "; the stream ", stream(30, F[4]), " = ", stream(31, F[1]), "; world ", Base.tls_world_age() == Base.get_world_counter())
