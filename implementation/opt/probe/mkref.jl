using Pkg
R="/p/projects/coen/julia-trait-bound"
Pkg.develop([PackageSpec(path="$R/$p") for p in ("TraitWorld","TraitTables","TraitCSV","TraitMakie","TraitDifferentialEquations")])
Pkg.status()
