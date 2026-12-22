# E-783: the program put in a system image with no --trim: the packages' code with instances at stand-ins.
push!(LOAD_PATH, joinpath(ENV["M384R_HERE"], "pkgs"))
Base.init_depot_path(); 
using Cm384r, Dm384r
include(joinpath(ENV["M384R_HERE"], "pkgs", "Rm384x.jl"))
