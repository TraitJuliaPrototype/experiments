# an extension of EP for EQ. EP brings EB, EQ brings EC, and EB has an extension for EC (EBECExt): while this image is written both of its triggers are
# loaded, but it is not, since {EB, EC} is no subset of {EP, EQ}. The code names EC.T, whose method that extension adds. No pirate.
module EPEQExt
using EP, EQ
EP.h(::EQ.Q) = EP.EB.f(EQ.EC.T())
const SEEN = Base.get_extension(EP.EB, :EBECExt) !== nothing
precompile(EP.h, (EQ.Q,))
end
