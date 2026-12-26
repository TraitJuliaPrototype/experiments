# an error's hint: the handlers are values in a table of the image, five objects deep (`Base.Experimental._hint_handlers`)
using TraitWorld
struct Dog; n::Int; end
function (@main)(args::Vector{String})
    try
        getfield(Dog(1), length(args) > 5 ? :n : :nn)
    catch e
        println(Core.stdout, sprint(showerror, e::Exception))
    end
    return 0
end
