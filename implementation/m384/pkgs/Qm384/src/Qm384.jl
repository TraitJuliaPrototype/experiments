# A second image on top of Pm384's: new instances, of both kinds, of its methods, with code; and lists of its own.
module Qm384
using Pm384
const P = Pm384
struct Q end
for f in (P.hashed, P.one, P.mixed, P.nohash, P.onenohash, P.none, P.single, P.many)
    P.inst(f, Union{Q,Nothing}); P.inst(f, Q)
end
own(x) = 1
P.inst(own, P.S); P.inst(own, Q); P.inst(own, P.N1); P.inst(own, Int)
u1(x::Q) = P.hashed(x); u2(x::Vector{Q}) = P.many(x); u3(x::Vector{Union{Q,Nothing}}) = P.mixed(x)
precompile(u1, (Q,)); precompile(u2, (Vector{Q},)); precompile(u3, (Vector{Union{Q,Nothing}},))
end
