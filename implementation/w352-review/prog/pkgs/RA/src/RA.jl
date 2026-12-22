# w352-review (E-718): methods unspecialized at a set's position and at a plain one; the instance is compiled at (Grow, Any)
module RA
using RP
fsn(@nospecialize(x::RP.Grow), @nospecialize(y)) = 1
@noinline fsn2(@nospecialize(x::RP.Grow), @nospecialize(y)) = (Base.donotdelete(x); 1)
end
