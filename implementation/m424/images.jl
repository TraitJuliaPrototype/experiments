# m424 (E-792): code of a package image that folded an application, by when the membership comes: before the image is
# loaded, after it, in the session, and one taken back.      images.jl <before|after|session|ended|none>
using TraitWorld
k = ARGS[1]
k == "before" && @eval using Dm424
using Am424, Bm424
k == "after" && @eval using Dm424
call(f, a...) = try string(Base.invokelatest(f, a...)) catch e; e isa TypeError ? "raises" : string(typeof(e)) end
ht() = (join((call(f, HT(1)) for f in (make, tried, invq)), " "))
mem() = (join((call(f, Mem(1)) for f in (makemem, triedmem)), " "))
loaded(f, T) = (m = only(methods(f)); mi = Base.method_instance(f, (T,)); mi === nothing || !isdefined(mi, :cache) ? "no code" : mi.cache.relocatability)
r = String[]; want = String[]
print(rpad(k, 8)); flush(stdout)
chk(x, w) = (print(" | ", x); flush(stdout); push!(r, x); push!(want, w))
k in ("session", "ended", "none") && chk(ht(), "raises raises raises")
k == "session" && @eval @implement Q AT
k in ("before", "after", "session") && chk(ht(), "1 made 2")
chk(mem(), "1 made")
if k == "ended"; Base.invokelatest(delete_membership, Q, Mem); chk(mem(), "raises raises"); end
println(r == want ? "  right" : "  WRONG, expected " * join(want, " | "))
