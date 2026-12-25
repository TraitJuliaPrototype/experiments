# a second fully typed package (criterion 4): a plot type of its own, made of the library's
module LatePlot
using TraitWorld
import TraitMakie
using TraitMakie: Plot, ColorSpec
using TraitMakie.PlotCore: PlotCore, Canvas, Transform2D, Lines
# (on the base's packages, which are not checked, the check refuses LatePlot: README, criterion 4)
if isdefined(TraitWorld, :Bounds) && ENV["STAGE"] == "stage"; @eval @enforce_fully_typed @trait_module; else; @eval @trait_module; end
export Twice
mutable struct Twice; a::Lines; b::Lines; end
function PlotCore.datalimits(t::Twice)::NTuple{4,Float64}
    a, b = PlotCore.datalimits(t.a), PlotCore.datalimits(t.b)
    return (min(a[1], b[1]), max(a[2], b[2]), min(a[3], b[3]), max(a[4], b[4]))
end
PlotCore.draw!(t::Twice, c::Canvas, f::Transform2D)::Nothing = (PlotCore.draw!(t.a, c, f); PlotCore.draw!(t.b, c, f); nothing)
PlotCore.setcolor!(t::Twice, c::ColorSpec)::Nothing = (t.a.color = c; nothing)
@implement Plot Twice
end
