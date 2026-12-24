"""
Tables of text for a terminal or a file, whose cells may be of any type, and a report of several parts.
"""
module TextTables

using TraitWorld
@warn_not_fully_typed @trait_module

export Table, addrow!, addcolumn!, table, markdown, csv, bar, Report, section!

struct Column
    name::String
    cells::Vector{String}
    align::Symbol               # :left or :right
end
Column(name, align) = Column(string(name), String[], align)
width(c::Column) = maximum(textwidth, c.cells; init = textwidth(c.name))
padded(c::Column, s) = c.align === :left ? rpad(s, width(c)) : lpad(s, width(c))

"""
    Table(names...; title = "", align = :left)

An empty table. `addrow!(t, cells...)` adds a row of any values.
"""
mutable struct Table
    title::String
    const columns::Vector{Column}
    digits::Int                 # significant digits of a float
    function Table(names...; title = "", align = :left, digits = 5)
        align in (:left, :right) || throw(ArgumentError("a column is aligned :left or :right, not $(repr(align))"))
        return new(title, [Column(name, align) for name in names], digits)
    end
end
ncolumns(t::Table) = length(t.columns)
nrows(t::Table) = isempty(t.columns) ? 0 : length(t.columns[1].cells)

# what a value looks like in a cell; a package may add a method for its own type
cell(x, digits) = sprint(print, x; context = :compact => true)
cell(x::AbstractString, digits) = replace(x, '\n' => ' ')
cell(x::AbstractFloat, digits) = isfinite(x) ? string(round(x; sigdigits = digits)) : string(x)
cell(::Union{Nothing,Missing}, digits) = "-"
cell(x::AbstractVector, digits) = join((cell(y, digits) for y in x), " ")

function addrow!(t::Table, cells...)
    if length(cells) != ncolumns(t)
        throw(DimensionMismatch("a row of $(length(cells)) cells for a table of $(ncolumns(t)) columns"))
    end
    for (c, x) in zip(t.columns, cells)
        push!(c.cells, cell(x, t.digits))
    end
    return t
end
function addcolumn!(t::Table, name, cells; align = :right)
    if !isempty(t.columns) && length(cells) != nrows(t)
        throw(DimensionMismatch("a column of $(length(cells)) cells for a table of $(nrows(t)) rows"))
    end
    push!(t.columns, Column(string(name), [cell(x, t.digits) for x in cells], align))
    return t
end

"""
    table(x; kws...)

A dictionary as a table of its keys and values, a vector of its positions and items, a vector of named tuples by their names.
"""
function table(d::AbstractDict; header = ("key", "value"), kws...)
    t = Table(header...; kws...)
    for (k, v) in d
        addrow!(t, k, v)
    end
    return t
end
function table(v::AbstractVector; header = ("", "value"), kws...)
    t = Table(header...; kws...)
    for (i, x) in enumerate(v)
        addrow!(t, i, x)
    end
    return t
end
function table(rows::AbstractVector{<:NamedTuple{names}}; kws...) where {names}
    t = Table(names...; kws...)
    for row in rows
        addrow!(t, values(row)...)
    end
    return t
end

"Sort the rows by the text of a column, or by `by` of it."
function Base.sort!(t::Table, name; by = identity, rev = false)
    i = findfirst(c -> c.name == string(name), t.columns)
    i === nothing && throw(ArgumentError("no column $(repr(string(name))) among $(join((c.name for c in t.columns), ", "))"))
    order = sortperm(t.columns[i].cells; by, rev)
    for c in t.columns
        permute!(c.cells, order)
    end
    return t
end

# text

rowtext(t::Table, i, sep) = rstrip(join((padded(c, c.cells[i]) for c in t.columns), sep))
function Base.show(io::IO, t::Table)
    isempty(t.title) || println(io, t.title)
    println(io, rstrip(join((padded(c, c.name) for c in t.columns), "  ")))
    print(io, join(("-"^width(c) for c in t.columns), "  "))
    for i in 1:nrows(t)
        print(io, '\n', rowtext(t, i, "  "))
    end
end

"Write the table in Markdown."
function markdown(io::IO, t::Table)
    println(io, "| ", join((padded(c, c.name) for c in t.columns), " | "), " |")
    println(io, "|", join((c.align === :left ? "---" : "---:" for c in t.columns), "|"), "|")
    for i in 1:nrows(t)
        println(io, "| ", join((padded(c, c.cells[i]) for c in t.columns), " | "), " |")
    end
end
quoted(s) = any(in(",\"\n"), s) ? string('"', replace(s, '"' => "\"\""), '"') : s
"Write the table as comma-separated values."
function csv(io::IO, t::Table)
    println(io, join((quoted(c.name) for c in t.columns), ","))
    for i in 1:nrows(t)
        println(io, join((quoted(c.cells[i]) for c in t.columns), ","))
    end
end

"A bar of `x` out of `top`, `width` characters at most."
function bar(x, top; width = 20)
    n = clamp(round(Int, width * x / top), 0, width)
    return "█"^n
end

# reports

"Named parts, each any value that can be shown."
struct Report
    title::String
    parts::Vector{Pair{String,Any}}
end
Report(title) = Report(title, Pair{String,Any}[])
section!(r::Report, name, x) = (push!(r.parts, string(name) => x); r)
"The part computed by `f`; if it fails, the error's message."
function section!(f::Function, r::Report, name)
    x = try
        f()
    catch e
        "failed: " * sprint(showerror, e)
    end
    return section!(r, name, x)
end
function Base.show(io::IO, r::Report)
    println(io, r.title, '\n', "="^textwidth(r.title))
    for (name, x) in r.parts
        println(io, "\n# ", name)
        x isa AbstractString ? print(io, x) : show(io, MIME"text/plain"(), x)
        println(io)
    end
end

# compiled into the package's image
if ccall(:jl_generating_output, Cint, ()) == 1
    let t = Table("name", "value"; title = "sample")
        addrow!(t, "a", 1.0); addrow!(t, "b", 2); string(t); sprint(markdown, t); sprint(csv, t); table([1.0, 2.0])
        string(section!(Report("sample"), "table", t))
    end
end

end
