# how long a bundle takes where Julia is built for the release's processors: one package, a program of a few lines.
# Typed at a prompt, since a script that builds itself would run its own build lines
using TraitWorld, TraitCSV

main(args::Vector{String}) = println(length(TraitCSV.read(args[1])))

make_executable(main, "small")

make_executable(main, "small-app"; bundle = true)

make_executable(main, "small-app"; bundle = true)

run(`./small-app/bin/small-app visit1.csv`)

run(`du -sh small small-app`)
