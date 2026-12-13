# P2: an image's set S that joins GD's X (the rule leaves the membership S in X out), one member T of its own,
# code compiled at T and at S (an abstract field), all without GQ's method.
module GP2
using Traits, GD
@trait S
@implement GD.X S
struct T end
@implement S T
struct H; s::S; end
hp(t) = GD.f(t)
hh(h::H) = GD.f(h.s)
precompile(hp, (T,)); precompile(hh, (H,))
end
