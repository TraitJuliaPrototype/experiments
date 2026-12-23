# findings 482: what Julia's own inference says of a call whose every run raises, where a declared function is under it
using TraitWorld
println("isless(nothing, nothing): ", Base.return_types(isless, (Nothing, Nothing)), " <: ", Base.return_types(<, (Nothing, Nothing)), " ", Base.infer_exception_type(<, (Nothing, Nothing)))
println("(\"a\",) < (1,): ", Base.return_types(<, (Tuple{String}, Tuple{Int})), "; isless of them: ", Base.return_types(isless, (Tuple{String}, Tuple{Int})))
println("declared: ", isdefined(typeof(isless).name, :declared), ", <: ", isdefined(typeof(<).name, :declared), "; an operation: ", TraitWorld._is_operation_fn(typeof(isless)), ", ", TraitWorld._is_operation_fn(typeof(<)))
