#!/bin/bash
# ne8-review (E-763, finding 372): a checked package RNet whose entry rests on Base's `objectid` at a variable of its own
# (a residual), and a package RNetB in `@enforce_fully_typed` whose own `Base.objectid` answers a String. Is RNetB's
# precompile told (rule 19)? With the present check, with the engine. Then a checked call of RNet's entry at RNetB's type.
#     tools-local/onnode.sh -c 4 -m 24G -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd)
for st in off on; do ( export SETTING=$st; source $H/common.sh; D=$DB/net2-$1-$st; rm -rf $D; mkdir -p $D/p/{RNet,RNetB}/src; header
  TWU=7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14
  printf 'name = "RNet"\nuuid = "11111111-9b4d-4f6e-8a21-5d0c3b9e7f01"\nversion = "0.1.0"\n[deps]\nTraitWorld = "%s"\n' $TWU > $D/p/RNet/Project.toml
  printf 'name = "RNetB"\nuuid = "11111111-9b4d-4f6e-8a21-5d0c3b9e7f02"\nversion = "0.1.0"\n[deps]\nTraitWorld = "%s"\nRNet = "11111111-9b4d-4f6e-8a21-5d0c3b9e7f01"\n' $TWU > $D/p/RNetB/Project.toml
  cat > $D/p/RNet/src/RNet.jl <<'X'
module RNet
using TraitWorld
@enforce_fully_typed @trait_module
export ident
function ident(x::T)::UInt64 where {T}
    objectid(x) + UInt(1)
end
end
X
  cat > $D/p/RNetB/src/RNetB.jl <<'X'
module RNetB
using TraitWorld, RNet
@enforce_fully_typed @trait_module
export HB
struct HB; x::Int; end
Base.objectid(::HB) = "no id"
end
X
  export JULIA_DEPOT_PATH=$D/depot:$DEPOT:$R/.julia-depot:
  $J --project=$D/env -e "using Pkg; Pkg.develop([PackageSpec(path=\"$LIB\"), PackageSpec(path=\"$D/p/RNet\"), PackageSpec(path=\"$D/p/RNetB\")])" > $D/pkg.log 2>&1
  for p in RNet RNetB; do echo "-- $p's precompile, setting $st"; $J --project=$D/env -e "Base.compilecache(Base.identify_package(\"$p\")); println(\"$p: precompiled\")" 2>&1 | grep -v '^ *\[\|^ *@\|^Stack' | cut -c1-260 | head -12; done
  echo "-- a checked call at HB, setting $st"; $J --project=$D/env -e 'using TraitWorld, RNet, RNetB; r = try include_string(Main, "module D\nusing TraitWorld, RNet, RNetB\n@enforce_fully_typed @trait_module\nexport d\nd(x::HB)::UInt = ident(x)\nend"); "ACCEPTED" catch e; "REFUSED: " * first(replace(sprint(showerror, e), r"\s+" => " "), 400) end; println(r)' 2>&1 | grep 'ACC\|REF\|ERR' | head -3
); done | tee $H/logs/net2-$1.log
