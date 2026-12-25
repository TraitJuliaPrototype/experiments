# A proxy (README, criterion 3): the instances of the packages' own code, and of Julia's at their types, that the target session compiles though
# their signatures were known when the packages were precompiled (`list.txt`, from the stage's traced session), compiled into an image.
module Ahead
import REPL, TraitCSV, TraitMakie, TraitTables
const list = joinpath(@__DIR__, "list.txt"); include_dependency(list)
const done = [precompile(Core.eval(Ahead, Meta.parse(l))) for l in eachline(list)]
end
