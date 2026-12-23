module FTP2
using TraitWorld
# one block of the fully typed package (gen.py writes 2 of them, each with types, constants and names of its own)
module B1
using TraitWorld
@enforce_fully_typed @trait_module
export Body1, Force1, force1, Spring1, Drag1, World1, parsebody, readworld, total, step!, energy, byname, report, Cell1, worth1, sumcells, runblock, addforce!

struct Body1
    name::String
    x::Float64
    v::Float64
    m::Float64
    q0::Float64
end
"a force on a body: the package's trait, which a program's own type may join"
@trait Force1 begin
    force1(f::Force1, b::Body1)::Float64
end
struct Spring1; k::Float64; end
struct Drag1; c::Float64; end
@implement Force1 Spring1 begin
    force1(f, b) = -f.k * b.x * 1.0
end
@implement Force1 Drag1 begin
    force1(f, b) = b.v > 0.0 ? -f.c * b.v * b.v : f.c * b.v * b.v + 1.0
end
struct World1
    bodies::Vector{Body1}
    forces::Vector{Force1}
end

function parsebody(line::String)::Body1
    cells = split(line, ',')
    length(cells) == 4 || throw(ArgumentError("a body has 4 cells"))
    return Body1(String(cells[1]), parse(Float64, cells[2]), parse(Float64, cells[3]), parse(Float64, cells[4]), 0.0)
end
function readworld(text::String)::World1
    bodies = Body1[]
    for line in split(text, '\n')
        isempty(line) || push!(bodies, parsebody(String(line)))
    end
    return World1(bodies, Force1[Spring1(0.5), Drag1(0.1)])
end
addforce!(w::World1, f::Force1)::World1 = (push!(w.forces, f); w)
function total(w::World1, b::Body1)::Float64
    s = 0.0
    for f in w.forces
        s += force1(f, b)
    end
    return s
end
function step!(w::World1, dt::Float64)::World1
    for i in eachindex(w.bodies)
        b = w.bodies[i]
        v = b.v + dt * total(w, b) / b.m
        w.bodies[i] = Body1(b.name, b.x + dt * v, v, b.m, b.q0)
    end
    return w
end
function energy(w::World1)::Float64
    e = 0.0
    for b in w.bodies
        e += 0.5 * b.m * b.v * b.v
    end
    return e
end
"the kinetic energy by name, in the names' order"
function byname(w::World1)::Vector{Tuple{String,Float64}}
    d = Dict{String,Float64}()
    for b in w.bodies
        d[b.name] = get(d, b.name, 0.0) + 0.5 * b.m * b.v * b.v
    end
    out = Tuple{String,Float64}[]
    for k in sort(collect(keys(d)))
        push!(out, (k, d[k]))
    end
    return out
end
"what a cell is worth: a trait a program's own type joins"
@trait Cell1 begin
    worth1(c::Cell1)::Float64
end
@implement Cell1 Body1 begin
    worth1(c) = c.m
end
"generic code, compiled at the caller's cell type"
function sumcells(v::Vector{T})::Float64 where {T<:Cell1}
    s = 0.0
    for c in v
        s += worth1(c)
    end
    return s
end
function report(w::World1)::String
    parts = String[]
    for (k, e) in byname(w)
        push!(parts, string(k, "=", round(e; digits = 4)))
    end
    return join(parts, " ")
end
function runblock(text::String, n::Int)::String
    w = readworld(text)
    for _ in 1:n
        step!(w, 0.01)
    end
    return string("block 1: ", report(w), " total ", round(energy(w); digits = 4), " mass ", sumcells(w.bodies))
end
end
# one block of the fully typed package (gen.py writes 2 of them, each with types, constants and names of its own)
module B2
using TraitWorld
@enforce_fully_typed @trait_module
export Body2, Force2, force2, Spring2, Drag2, World2, parsebody, readworld, total, step!, energy, byname, report, Cell2, worth2, sumcells, runblock, addforce!

struct Body2
    name::String
    x::Float64
    v::Float64
    m::Float64
    q0::Float64
    q1::Float64
end
"a force on a body: the package's trait, which a program's own type may join"
@trait Force2 begin
    force2(f::Force2, b::Body2)::Float64
end
struct Spring2; k::Float64; end
struct Drag2; c::Float64; end
@implement Force2 Spring2 begin
    force2(f, b) = -f.k * b.x * 2.0
end
@implement Force2 Drag2 begin
    force2(f, b) = b.v > 0.0 ? -f.c * b.v * b.v : f.c * b.v * b.v + 2.0
end
struct World2
    bodies::Vector{Body2}
    forces::Vector{Force2}
end

function parsebody(line::String)::Body2
    cells = split(line, ',')
    length(cells) == 4 || throw(ArgumentError("a body has 4 cells"))
    return Body2(String(cells[1]), parse(Float64, cells[2]), parse(Float64, cells[3]), parse(Float64, cells[4]), 0.0, 0.0)
end
function readworld(text::String)::World2
    bodies = Body2[]
    for line in split(text, '\n')
        isempty(line) || push!(bodies, parsebody(String(line)))
    end
    return World2(bodies, Force2[Spring2(0.5), Drag2(0.1)])
end
addforce!(w::World2, f::Force2)::World2 = (push!(w.forces, f); w)
function total(w::World2, b::Body2)::Float64
    s = 0.0
    for f in w.forces
        s += force2(f, b)
    end
    return s
end
function step!(w::World2, dt::Float64)::World2
    for i in eachindex(w.bodies)
        b = w.bodies[i]
        v = b.v + dt * total(w, b) / b.m
        w.bodies[i] = Body2(b.name, b.x + dt * v, v, b.m, b.q0, b.q1)
    end
    return w
end
function energy(w::World2)::Float64
    e = 0.0
    for b in w.bodies
        e += 0.5 * b.m * b.v * b.v
    end
    return e
end
"the kinetic energy by name, in the names' order"
function byname(w::World2)::Vector{Tuple{String,Float64}}
    d = Dict{String,Float64}()
    for b in w.bodies
        d[b.name] = get(d, b.name, 0.0) + 0.5 * b.m * b.v * b.v
    end
    out = Tuple{String,Float64}[]
    for k in sort(collect(keys(d)))
        push!(out, (k, d[k]))
    end
    return out
end
"what a cell is worth: a trait a program's own type joins"
@trait Cell2 begin
    worth2(c::Cell2)::Float64
end
@implement Cell2 Body2 begin
    worth2(c) = c.m
end
"generic code, compiled at the caller's cell type"
function sumcells(v::Vector{T})::Float64 where {T<:Cell2}
    s = 0.0
    for c in v
        s += worth2(c)
    end
    return s
end
function report(w::World2)::String
    parts = String[]
    for (k, e) in byname(w)
        push!(parts, string(k, "=", round(e; digits = 4)))
    end
    return join(parts, " ")
end
function runblock(text::String, n::Int)::String
    w = readworld(text)
    for _ in 1:n
        step!(w, 0.01)
    end
    return string("block 2: ", report(w), " total ", round(energy(w); digits = 4), " mass ", sumcells(w.bodies))
end
end
end
