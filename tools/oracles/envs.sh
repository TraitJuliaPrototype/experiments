# The projects the oracles run in, made for the tree under test (sourced by oracles.sh and record.sh; needs R, H, J, LIB, OUT).
# The manifests in env/ name the main workspace by absolute paths: used as they are from a stage's root, they load the merged
# library, and the stage's own is never tested (found at stage prt; the rows `suites` of every stage before it).

# env_for <name>: env/<name> copied to $OUT/env/<name>, each path in the root R, the library's at LIB; prints the directory
env_for() {
  local d=$OUT/env/$1 w; mkdir -p "$d"
  w=$(sed -n 's|^path = "\(/.*\)/TraitWorld"$|\1|p' "$H/env/$1/Manifest.toml" | head -1)
  sed -e "s|\"$w/wt/w195a-tde|\"$w/TraitDifferentialEquations|" -e "s|\"$w/TraitWorld\"|\"$LIB\"|" -e "s|\"$w/|\"$R/|" "$H/env/$1/Manifest.toml" > "$d/Manifest.toml.$$"
  sed '/^\[sources\]/,/^$/d' "$H/env/$1/Project.toml" > "$d/Project.toml.$$"
  mv "$d/Manifest.toml.$$" "$d/Manifest.toml"; mv "$d/Project.toml.$$" "$d/Project.toml"
  echo "$d"
}
# lib_is <project>: nothing where the library that the project loads is LIB; else one line that says so, for the oracle's fails
lib_is() {
  local got want=$(realpath "$LIB")
  got=$(cd "$1" && $J --startup-file=no --project="$1" -e 'print(realpath(dirname(dirname(Base.locate_package(Base.PkgId(Base.UUID("7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"), "TraitWorld"))))))' 2>&1 | tail -1)
  [ "$got" = "$want" ] || { echo "the project $1 loads the library $got, not $want"; return 1; }
}
