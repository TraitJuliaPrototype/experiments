# ne8: KE's second extension, which its check passes.
module KEExtFine
using TraitWorld, KE, KTrig2
@enforce_fully_typed @trait_module
KE.size1(x::TV)::Int = x.x
end
