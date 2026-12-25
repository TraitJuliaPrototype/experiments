# loop.jl: a loop whose variable a faulty method widens, and the method repaired: does the check, asked again in the session, see the repair? The widened call has
# more methods than inference looks at, so the code's last word on the call names none of them
using TraitWorld
step(x::Int) = Base.inferencebarrier(x + 1)
step(x::Float64) = x; step(x::String) = x; step(x::Symbol) = x; step(x::Char) = x
function main(args::Vector{String})
    x = 1
    for a in args; x = step(x); end
    println(x)
    return 0
end
ok() = isfullytyped(fully_typed(main, (Vector{String},)))
println("with the fault: ", ok())
step(x::Int) = x + 1
println("repaired: ", Base.invokelatest(ok), "; a session's answer for the code as it was first inferred: ", Base.return_types(main, (Vector{String},)))
