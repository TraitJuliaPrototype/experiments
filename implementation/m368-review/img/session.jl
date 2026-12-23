using TraitWorld
ARGS[1] == "image" ? (@eval using ImgT) : include(ARGS[1])
using .ImgT: PP, QQ, RR, AA, A1, A2, A3, A4, Bx, cf, cg, ck, wide, h, f, g, k
struct E1 end; struct E2 <: AA end
ME = :MethodError
in_ = Dict(A1 => [:P], A2 => [:Q], A3 => [:P, :Q], A4 => Symbol[], E1 => Symbol[], E2 => Symbol[], Int => Symbol[])
wantf(T) = T === Int ? 4 : (p = :P in in_[T]; q = :Q in in_[T]; T <: AA ? 3 : p && q ? ME : p ? 1 : q ? 2 : 0)     # (a closed type before a set)
# (`Union{QQ,Int}` counts as more specific than `PP` through its closed part Int: the order as it stands, findings 477 and 496)
function wantg(T); T === PP ? 3 : T === QQ ? 2 : T === Union{PP,A2} ? 4 : T === Union{PP,A1} ? 1 : (p = :P in in_[T]; q = :Q in in_[T] || T === Int; q ? 2 : p ? 1 : q ? 2 : 0); end
n = 0
function say(what, got, want); global n += 1; println("r $n $what $got", got == want ? "" : "  WRONG, want $want"); end
function round_(when)
    for T in (A1, A2, A3, A4, E1, E2, Int); x = T === Int ? 1 : T(); say("$when f($T)", Base.invokelatest(cf, x), wantf(T)); say("$when wide", Base.invokelatest(wide, Any[x, x])[2], wantf(T)); end
    for T in (PP, QQ, Union{PP,A1}, Union{PP,A2}, A1, A2, A3, A4, E1, E2, Int); b = Bx{T}(); w = wantg(T)
        T === Union{PP,A2} && :P in in_[A2] && (w = 4); T === PP || T === QQ || say("$when g(Bx{$T})", Base.invokelatest(cg, b), w); end
    say("$when g(Bx{PP})", Base.invokelatest(cg, Bx{PP}()), 3)
    say("$when h", Base.invokelatest(h, PP[], A1()), PP); say("$when k", Base.invokelatest(ck, A1[], A2()), :P in in_[A2] ? ME : 1); say("$when k2", Base.invokelatest(ck, E1[], A1()), :P in in_[E1] ? ME : 2); say("$when k3", Base.invokelatest(ck, E1[], 1), :P in in_[E1] ? 1 : 0)
end
round_("start")
@implement PP E1; push!(in_[E1], :P); round_("E1 in PP")
@implement QQ E1; push!(in_[E1], :Q); round_("E1 in QQ")
delete_membership(PP, E1); filter!(!=(:P), in_[E1]); round_("E1 out of PP")
@implement PP E2; push!(in_[E2], :P); round_("E2 in PP")
delete_membership(QQ, A2); filter!(!=(:Q), in_[A2]); round_("A2 out of QQ")
@implement PP A2; push!(in_[A2], :P); round_("A2 in PP")
delete_membership(PP, A3); filter!(!=(:P), in_[A3]); round_("A3 out of PP")
