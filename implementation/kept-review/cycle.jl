# cycle.jl: does the note that code read the program's members reach a caller through an inference cycle?
#   limited: the reader is a member of a cycle below a call that inference limited: neither it nor the frames between have code or a record
#   plain:   the reader is a member of a cycle that has code (the record's rows name it)
# Two programs that differ in the members they make; the second's answer against one from nothing.
using TraitWorld
const TW = TraitWorld
module Lim
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
# (a pattern's members are those the program makes)
struct Pet{T}; x::T; end
legs(::Pet{T}) where {T} = 4::Int
@implement Animal Pet{T} where {T}
const R = Ref{Animal}()
loud(::Pet{Int}) = 1; loud(::Pet{String}) = Base.inferencebarrier(1)
sel(n::Int) = n > 5
# the reader, in a cycle with `f` at the types inference limits the call to; `aux` at the first types does not read
aux(t::Int, n::Int) = 0
aux(t, n::Int) = sel(n) ? loud(R[]) : f(t, n - 1)
f(t, n::Int) = n == 0 ? 0 : n == 3 ? aux(t, n) : f((t,), n - 1)
top(n::Int) = f(1, n)
use(n::Int) = top(n) + 1
one(args::Vector{String}) = (R[] = Pet(1); println(use(length(args))); 0)
two(args::Vector{String}) = (R[] = Pet(1); length(args) > 9 && (R[] = Pet("a")); println(use(length(args))); 0)
# a plain cycle, called through two matches each
g(t::Int, n::Int) = n == 0 ? 0 : h(t, n)
h(t::Int, n::Int) = sel(n) ? loud(R[]) : g(t, n - 1)
gtop(n::Int) = g(1, n)
guse(n::Int) = gtop(n) + 1
gone(args::Vector{String}) = (R[] = Pet(1); println(guse(length(args))); 0)
gtwo(args::Vector{String}) = (R[] = Pet(1); length(args) > 9 && (R[] = Pet("a")); println(guse(length(args))); 0)
end
verdict(f) = (r = Base.invokelatest(fully_typed, f, (Vector{String},)); (isfullytyped(r), sprint(show, MIME("text/plain"), r)))
nothing_kept(f) = (TW._drop_kept_checks!(); isdefined(TW, :_KEEP_CHECKS) && (TW._KEEP_CHECKS[] = false); r = verdict(f); TW._drop_kept_checks!(); isdefined(TW, :_KEEP_CHECKS) && (TW._KEEP_CHECKS[] = true); r)
if get(ARGS, 1, "") == "show"; println(verdict(Lim.gone)[2]); exit(); end
for (a, b) in (get(ARGS, 1, "") == "plain" ? ((Lim.gone, Lim.gtwo),) : ((Lim.one, Lim.two),))
    println("asking"); flush(stdout); @time ka = verdict(a); kb = verdict(b); na = nothing_kept(a); nb = nothing_kept(b)
    println(a, ": kept ", ka[1], " from nothing ", na[1]); println(b, ": kept ", kb[1], " from nothing ", nb[1], kb[1] == nb[1] ? "" : "   <<<<<< DIFFERENT")
end
if isdefined(TW, :_KEPT_FOR_NONE)
    verdict(Lim.one); println("kept for none: ", [mi.specTypes for mi in TW._KEPT_FOR_NONE if mi.def.module === Lim])
    for f in (Lim.top, Lim.use, Lim.f, Lim.aux), m in methods(f), mi in Base.specializations(m)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            println(mi.specTypes, " ", ci.owner === TW._BUILD_BASE ? "KEPT" : ci.owner === nothing ? "session" : "own", " ", ci.rettype, " ", ci.max_world == typemax(UInt) ? "holds" : "ended")
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
end
