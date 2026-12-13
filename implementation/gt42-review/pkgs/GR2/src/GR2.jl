# P2: a later package puts Base's Int under GP2's S.
module GR2
using Traits, GP2
@implement GP2.S Int
end
