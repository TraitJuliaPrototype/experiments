# project: TraitWorld
# Gate (W-192 FT-A1; compiler §5.5, traits §5.13): a set-in-set membership taken back unorders the methods at the two
# sets. With `QA6 <: QB6`, `f6(::QA6)` is more specific than `f6(::QB6)` (compiler §5.2) and keeps its fast path; once
# the membership is taken back the two sets are unrelated and `S6`, a member of both, makes the call ambiguous: dispatch
# answers so with the lookup's fast stop on and off, `Base.isambiguous` says so, and a caller compiled at `S6` before the
# removal ends with it (the Opus review of FT-A1, H4, probe Q6).
#     julia --project=<TraitWorld> n106_removal_unorders.jl
using TraitWorld, Test
latest(f, args...) = Base.invokelatest(f, args...)
@trait QA6
@trait QB6
@implement QB6 QA6
struct S6 end
@implement QA6 S6
@implement QB6 S6
f6(@nospecialize(x::QB6)) = :b
f6(@nospecialize(x::QA6)) = :a
caller(x::S6) = f6(x)
amb(f, x) = try f(x) catch e; e isa MethodError ? :ambiguous : rethrow() end
@test latest(f6, Base.inferencebarrier(S6())) === :a
@test latest(caller, S6()) === :a
mA = only([q for q in methods(f6) if q.sig == Tuple{typeof(f6), QA6}])
mB = only([q for q in methods(f6) if q.sig == Tuple{typeof(f6), QB6}])
delete_membership(QB6, QA6)
@test !latest(() -> QA6 <: QB6)
@test latest(amb, f6, Base.inferencebarrier(S6())) === :ambiguous
@test latest(amb, caller, S6()) === :ambiguous
@test latest(() -> Base.isambiguous(mB, mA))
@test mA.dispatch_status & 0x2 == 0
last = ccall(:jl_set_dispatch_fast_stop, Cint, (Cint,), 0)
@test latest(amb, f6, Base.inferencebarrier(S6())) === :ambiguous
ccall(:jl_set_dispatch_fast_stop, Cint, (Cint,), last)
println("n106_removal_unorders: OK")
