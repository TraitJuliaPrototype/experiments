# pairs-typed-callers.jl [name…] : the cases of plain/pairs.jl with its three values `const`, so that Julia infers each case's body as it infers a function
# of a program (in pairs.jl the globals have no type, and every package's function is reached by a dynamic call). All cases, or the ones named.
s = split(read(joinpath(@__DIR__, "plain", "pairs.jl"), String), '\n')
keep(l) = !startswith(l, "case(") || startswith(l, "case(f,") || isempty(ARGS) || any(a -> startswith(l, "case(\"$a\")"), replace.(ARGS, "_" => " "))
include_string(Main, join((replace(l, r"^(ms|rb|xs) = " => s"const \1 = ") for l in s if keep(l)), '\n'), "pairs.jl")
