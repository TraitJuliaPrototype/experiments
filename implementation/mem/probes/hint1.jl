# an error's hint: the handlers are values in a table of the image, five objects deep (`Base.Experimental._hint_handlers`)
using TraitWorld
struct Dog; n::Int; end
function (@main)(args::Vector{String})
    try
        getfield(Dog(1), length(args) > 5 ? :n : :nn)
    catch e
        io = IOBuffer(); Base.Experimental.show_error_hints(io, e); print(Core.stdout, "[", String(take!(io)), "]\n")
    end
    return 0
end
