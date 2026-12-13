# Probe 1 as images: owns only N <: PA1.OldY, and declares Int a member of N, which makes the pair (Int, OldY).
module PB1
using TraitWorld, PA1
@trait N <: PA1.OldY
@implement N Int
end
