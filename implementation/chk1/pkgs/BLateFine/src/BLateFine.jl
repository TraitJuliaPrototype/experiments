# chk1, gate n252: a later package whose method of the function handed on keeps its declaration
module BLateFine
using TraitWorld, BGive
@enforce_fully_typed @trait_module
export My
struct My; x::Int; end
BGive.good(x::My)::Bool = x.x > 0
end
