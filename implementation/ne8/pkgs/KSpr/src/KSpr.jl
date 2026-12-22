# ne8: a checked package whose entry rests on the printing of a `Vector`, among the code of Julia that the first check of
# a session ends (`TW._build_base`, finding 385).
module KSpr
using TraitWorld
@enforce_fully_typed @trait_module
export text
text(x::Int)::Int = ncodeunits(Base.print_to_string([x]))
end
