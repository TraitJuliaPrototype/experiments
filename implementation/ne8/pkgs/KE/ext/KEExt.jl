# ne8: KE's extension, checked in warn mode: its method at TT passes, the one at TU is refused, so the extension is.
module KEExt
using TraitWorld, KE, KTrig
@warn_not_fully_typed @trait_module
KE.size1(x::TT) = x.x
KE.size1(x::TU) = x.x + "a"
end
