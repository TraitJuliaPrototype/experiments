#-- rt
@time "infer the result" Base.infer_return_type(main, Tuple{Vector{String}})
#-- source
@time "the definitions to replay" TraitWorld._source_of(main, Tuple{Vector{String}}, nothing);
#-- beside
@time "the errors' report, defined" b = TraitWorld._beside_main();
#-- check
@time "the check" TraitWorld._check_before_build(main, (Vector{String},); beside = b);
#-- build 1
@time "the whole build" make_executable(main, "decay"; keep = true)
#-- build 2
@time "the whole build" make_executable(main, "decay2"; keep = true)
#-- where
foreach(println, filter(d -> isfile(joinpath(d, "driver.jl")), readdir(tempdir(); join = true)))
