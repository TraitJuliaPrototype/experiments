# w316-review (E-680): calls at boxes another package makes, compiled into this package's image.
module PkgB316
using TraitWorld, PkgA316
use_a(n) = gsz(PkgA316.mk(n))                          # a box made in PkgA316, called here
use_b(n) = gsz(Dynamic{Grow}(FW(n)))                    # a box of PkgA316's member made here
use_good(n) = gsz(PkgA316.mkgood(n))                    # the control: a member whose check passes
precompile(use_a, (Int,)); precompile(use_b, (Int,)); precompile(use_good, (Int,))
end
