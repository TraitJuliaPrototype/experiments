# P2: an unrelated package (not a dependency of GP2) with a method at GD's set X.
module GQ
using GD
GD.f(::GD.X) = :q
end
