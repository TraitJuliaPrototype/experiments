# CF27 (chk4): `@info` in a checked package
(id = "CF27", way = "`@info` in a checked package", finding = "chk4", expect = :pass,
 package = raw"""
module N_CF27
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::Int)::Int
@info "x" x
return x
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF27, :(g(1))); true; catch; false; end"""))
