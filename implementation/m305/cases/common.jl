# m305 (W-196, E-626): what every probe case shares. A trait `Grow` with two operations: `gsz`, which the case's root
# call reaches through `gtwice`, and `gnext`, which only a member's check infers (it checks every operation at the
# member), so that a member noted by `gnext`'s code is noted inside a check, not by the root. `gtwice` and `down` are
# methods at the set: a call of them at a member notes the member (compiler §10.4).
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
    gnext(x::Grow)::Int
end
const D = Ref(false)          # a branch the check's inference reaches and no run takes
const LEFT = Ref(0)           # the levels a run of `down` goes
gtwice(x::Grow) = 2 * gsz(x)
down(x::Grow) = gnext(x)
# the members of `Grow` the library holds an answer for, passed or failed (compiler §10.4: by the queue or at dispatch)
function answers()
    lock(TraitWorld._CHECKED_LOCK)
    try
        return Any[(k[1], v === nothing ? :passed : :failed) for (k, v) in TraitWorld._CHECKED
                   if k isa Tuple && k[2] === Grow && !(v isa TraitWorld.InProgress)]
    finally
        unlock(TraitWorld._CHECKED_LOCK)
    end
end
nest(F, T, n) = n == 0 ? T : F{nest(F, T, n - 1)}     # F nested n times around T
