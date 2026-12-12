# E-581 (FT-S3): the package image with and without the package check. Precompiles the package twice (as E-579's
# gt39.jl), keeps each image's files apart, and inspects each in a process of its own (inspect.jl).
#     julia --project=<env> image.jl <package> <module> <label> <outdir>
pkg, modname, label, outdir = ARGS
J = joinpath(Sys.BINDIR, "julia"); proj = Base.active_project()
println("E-581 image ", label, ": julia ", Base.GIT_VERSION_INFO.commit_short, "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)))
run(pipeline(`$J --startup-file=no --project=$proj -e "using $pkg"`; stdout = devnull, stderr = devnull))
for check in (false, true)
    env = copy(ENV)
    check ? (env["JULIA_TW_PACKAGE_CHECK"] = modname) : delete!(env, "JULIA_TW_PACKAGE_CHECK")
    code = "p = Base.compilecache(Base.identify_package(\"$pkg\")); println(\"FILES \", join(p isa Tuple ? collect(p) : [p], \" \"))"
    txt = read(pipeline(setenv(`$J --startup-file=no --project=$proj -e $code`, env); stderr = stdout), String)
    files = split(match(r"FILES (.*)", txt).captures[1])
    d = joinpath(outdir, string(label, check ? "-with" : "-without")); mkpath(d)
    for f in files; cp(f, joinpath(d, basename(f)); force = true); end
    ji = joinpath(d, basename(files[1])); so = joinpath(d, basename(files[2]))
    println("\n### ", check ? "with" : "without", " the check: ", ji)
    print(read(`$J --startup-file=no --project=$proj $(joinpath(@__DIR__, "inspect.jl")) $ji $so $pkg`, String))
end
