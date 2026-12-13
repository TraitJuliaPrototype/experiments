# P4 (FT-L): the replays of the methods whose variable another argument binds, at an image's activation. GP4's set Y4
# joins GD's X4 (a set of an earlier image), and GD's V4 and W4 join Y4: a store of either into a Vector{X4}, and a
# generic method whose first argument binds the variable, compiled before GP4 loads, must take the memberships.
module GP4
using Traits, GD
@trait Y4
Traits.declare_membership(Y4, GD.X4, @__MODULE__)
Traits.declare_membership(GD.V4, Y4, @__MODULE__)
Traits.declare_membership(GD.W4, Y4, @__MODULE__)
end
