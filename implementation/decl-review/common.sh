# decl-review: the trees and the setting. Both arms: ARM=new (julia decl, TraitWorld 5757180), ARM=base (julia 308e704cce, TraitWorld 8a2a157).
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd); export W AH
if [ "${ARM:-new}" = fix ]; then export JT=$W/decl-julia LIB=$W/decl-rv-fix; elif [ "${ARM:-new}" = base ]; then export JT=$W/chk4-julia LIB=$W/sc2-tw; else export JT=$W/decl-julia LIB=$W/decl-rv-tw; fi
export DB=$W/decl-rv-depot; mkdir -p $DB $W/decl-rv-tmp
source $AH/../ne8b/common.sh
