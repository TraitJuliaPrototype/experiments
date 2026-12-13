# FT-A1 review, probe Q6 (question 5): a set-in-set membership taken back unorders two sets' methods (compiler §5.2:
# between sets, by subtyping). The fast path of the method at the subset was set at its insertion, while the subset
# was under the other set; could join does not cover a removal (the stage's choice 4), and the removal's walk
# (`membership_removal_walk_one`) updates no fast path and no interference.
#   julia --project=<TraitWorld> q6.jl
using TraitWorld
latest(f, args...) = Base.invokelatest(f, args...)
@trait QA6
@trait QB6
@implement QB6 QA6               # a trait a member of a trait (traits §5.9): QA6 <: QB6
struct S6 end
@implement QA6 S6
@implement QB6 S6                # S6 a member of QB6 by an entry of its own too
f6(@nospecialize(x::QB6)) = :b
f6(@nospecialize(x::QA6)) = :a   # more specific while QA6 <: QB6
r0 = latest(f6, Base.inferencebarrier(S6()))
mA = only([q for q in methods(f6) if q.sig == Tuple{typeof(f6), QA6}])
fp0 = mA.dispatch_status & 0x2 != 0
delete_membership(QB6, QA6)
sub = latest(() -> QA6 <: QB6)
amb = latest(() -> Base.isambiguous(only([q for q in methods(f6) if q.sig == Tuple{typeof(f6), QB6}]), mA))
r = latest(() -> try f6(Base.inferencebarrier(S6())) catch e; e isa MethodError ? :ambiguous : :error end)
println("  before: f6(S6()) = $r0, f6(::QA6) fast path $fp0; after the removal: QA6 <: QB6 $sub, isambiguous $amb, f6(::QA6) fast path ",
        mA.dispatch_status & 0x2 != 0)
println("Q6 move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": f6(S6()) = $r (want ambiguous): stale ", Int(r !== :ambiguous))
# the same questions with the lookup's fast stop off (the stage's tool, `jl_set_dispatch_fast_stop`): what the method table
# answers when no fast path is read
last = ccall(:jl_set_dispatch_fast_stop, Cint, (Cint,), 0)
r2 = latest(() -> try f6(Base.inferencebarrier(S6())) catch e; e isa MethodError ? :ambiguous : :error end)
amb2 = latest(() -> Base.isambiguous(only([q for q in methods(f6) if q.sig == Tuple{typeof(f6), QB6}]), mA))
n2 = length(latest(() -> Base._methods_by_ftype(Tuple{typeof(f6), S6}, -1, Base.get_world_counter())))
ccall(:jl_set_dispatch_fast_stop, Cint, (Cint,), last)
println("Q6 fast stop off: f6(S6()) = $r2, isambiguous $amb2, matches at Tuple{typeof(f6), S6}: $n2")
