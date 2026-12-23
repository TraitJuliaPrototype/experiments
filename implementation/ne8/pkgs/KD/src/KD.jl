# ne8: a dependent of KP as a package: its pass rests on KP's, taken from KP's image while this one is written.
module KD
using TraitWorld, KP
@enforce_fully_typed @trait_module
export viakp
viakp(x::Int)::Int = pick(x) + inc(x)
end
