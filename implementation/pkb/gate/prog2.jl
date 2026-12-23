using TraitWorld
using FTP2
# the program's block: a type of its own that joins the package's trait, generic code of the package at types of its own
module P1
using TraitWorld, FTP2
using FTP2.B1
@enforce_fully_typed @trait_module
export runprog
struct Wind1; speed::Float64; end
@implement Force1 Wind1 begin
    force1(f, b) = f.speed * b.m - 1.0
end
struct Reading1; id::Int; value::Float64; end
@implement Cell1 Reading1 begin
    worth1(c) = c.value * 1.0
end
function runprog(text::String, n::Int)::String
    w = readworld(text)
    addforce!(w, Wind1(0.25))
    for _ in 1:n
        step!(w, 0.01)
    end
    rs = Reading1[]
    for i in eachindex(w.bodies)
        push!(rs, Reading1(i, w.bodies[i].x))
    end
    return string(report(w), " readings ", round(sumcells(rs); digits = 4))
end
end
# the program's block: a type of its own that joins the package's trait, generic code of the package at types of its own
module P2
using TraitWorld, FTP2
using FTP2.B2
@enforce_fully_typed @trait_module
export runprog
struct Wind2; speed::Float64; end
@implement Force2 Wind2 begin
    force2(f, b) = f.speed * b.m - 2.0
end
struct Reading2; id::Int; value::Float64; end
@implement Cell2 Reading2 begin
    worth2(c) = c.value * 2.0
end
function runprog(text::String, n::Int)::String
    w = readworld(text)
    addforce!(w, Wind2(0.25))
    for _ in 1:n
        step!(w, 0.01)
    end
    rs = Reading2[]
    for i in eachindex(w.bodies)
        push!(rs, Reading2(i, w.bodies[i].x))
    end
    return string(report(w), " readings ", round(sumcells(rs); digits = 4))
end
end
