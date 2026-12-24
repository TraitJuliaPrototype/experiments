# misc.jl: a small program whose ends are compared (misc.sh): arguments, exit codes, errors, what a type and a struct print
using TraitWorld
struct Dose
    mg::Float64
    name::String
end
@trait Drug begin
    dose(d::Drug)::Dose
end
struct Empty <: Exception
    where::Any
end
struct Aspirin end
@implement Drug Aspirin begin
    dose(::Aspirin) = Dose(500.0, "aspirin")
end
total(xs::Vector{Dose}) = sum(x.mg for x in xs)
# (not fully typed: `stdin` is known as an `IO` only)
loose(args::Vector{String}) = (println(uppercase(readline(stdin))); 0)
function main(args::Vector{String})
    isempty(args) && (println("no arguments"); return 0)
    k = args[1]
    if k == "args"
        println(length(args)); foreach(a -> println('[', a, ']'), args)
    elseif k == "code"
        return 7
    elseif k == "exit"
        exit(3)
    elseif k == "error"
        error("this went wrong")
    elseif k == "bounds"
        println([1.0, 2.0][length(args) + 5])
    elseif k == "key"
        println(Dict("a" => 1)[args[end]])
    elseif k == "domain"
        println(sqrt(-Float64(length(args))))
    elseif k == "parse"
        println(parse(Int, "12x"))
    elseif k == "own"
        throw(Empty(Dose(1.0, "x")))
    elseif k == "text"
        throw("a text")
    elseif k == "show"
        d = dose(Aspirin()); println(d); println(Dose); println(total([d, d]))
    elseif k == "atexit"
        atexit(() -> println("bye")); println("hello")
    elseif k == "program"
        println(basename(PROGRAM_FILE), " ", length(ARGS))
    end
    return 0
end
