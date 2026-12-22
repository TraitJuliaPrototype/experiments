# w352-review (E-718): code in an image whose edge is RA.fsn's instance at (Grow, Any), called at GV; three forms of the call
module RB
using RA, RP
const gv = RP.GV(1)
use() = RA.fsn(gv, "y")
@noinline ni(@nospecialize(x::RP.Grow), @nospecialize(y)) = RA.fsn2(x, y)
use2() = RA.fsn2(gv, "y")
use3(r) = RA.fsn2(r[], "y")
r3() = use3(Ref(gv))
use(); use2(); r3(); ni(gv, "y")
precompile(ni, (RP.Grow, Any))
precompile(use, ()); precompile(use2, ()); precompile(r3, ()); precompile(use3, (Base.RefValue{RP.GV{Int}},))
end
