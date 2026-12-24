module OrO # plain, above OrF: enters the cycles from the plain side, with constants too
import OrF, OrP
o(x) = OrF.r(x, 3); k() = OrF.r(1, 2); q(x) = OrP.bnd(OrF.r2, x, 2); t(x) = OrF.s(x, 2)
o(1); k(); q(1); t(1)
end
