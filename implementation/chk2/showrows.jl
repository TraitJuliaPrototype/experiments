struct Row; a::String; x::Float64; end
function (@main)(args::Vector{String})::Cint
    v = Row[Row("a", 1.0), Row("b", 2.0)]
    println(Core.stdout, sprint(show, MIME("text/plain"), v))
    return 0
end
