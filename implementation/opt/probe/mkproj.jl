using Pkg
R="/p/projects/coen/julia-trait-bound/wt/opt-root"
Pkg.develop([PackageSpec(path="$R/$p") for p in ("TraitWorld","TraitTables","TraitCSV","TraitMakie","TraitMakie/baselines/PlainPlots")])
Pkg.add(["InlineStrings","DataFrames","CSV","Tables","Test"])
Pkg.status()
