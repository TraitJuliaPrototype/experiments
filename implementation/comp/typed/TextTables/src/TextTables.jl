"""
Tables of text for a terminal or a file, whose cells may be of any type, and a report of several parts.
"""
module TextTables

using TraitWorld
@warn_not_fully_typed @trait_module

export Table, addrow!, addcolumn!, table, markdown, csv, bar, Report, section!
public cell

struct Column
    name::String
    cells::Vector{String}
    align::Symbol               # :left or :right
end
Column(name::String, align::Symbol) = Column(name, String[], align)
width(c::Column) = maximum(textwidth, c.cells; init = textwidth(c.name))
padded(c::Column, s::String) = c.align === :left ? rpad(s, width(c)) : lpad(s, width(c))

"""
    Table(names...; title = "", align = :left)

An empty table. `addrow!(t, cells...)` adds a row of any values.
"""
mutable struct Table
    title::String
    const columns::Vector{Column}
    digits::Int                 # significant digits of a float
    function Table(names::String...; title::String = "", align::Symbol = :left, digits::Int = 5)
        align in (:left, :right) || throw(ArgumentError("a column is aligned :left or :right, not $(repr(align))"))
        return new(title, Column[Column(name, align) for name in names], digits)        # F: [Column(…) …]
    end
end
ncolumns(t::Table) = length(t.columns)
nrows(t::Table) = isempty(t.columns) ? 0 : length(t.columns[1].cells)

# what a value looks like in a cell; a package may add a method for its own type
@declare cell(x, digits::Int)::String
cell(x, digits::Int) = sprint(print, x; context = :compact => true)
cell(x::Union{String,SubString{String}}, digits::Int) = replace(x, '\n' => ' ')
cell(x::Union{Float64,Float32}, digits::Int) = isfinite(x) ? string(round(x; sigdigits = digits)) : string(x)
cell(::Union{Nothing,Missing}, digits::Int) = "-"
function cell(x::All{AbstractVector,Reiterable{T}}, digits::Int) where {T}
    # F: join((cell(y, digits) for y in x), " ")
    texts = String[]
    for y in x
        push!(texts, cell(y, digits))
    end
    return join(texts, " ")
end

function addrow!(t::Table, cells...)
    if length(cells) != ncolumns(t)
        throw(DimensionMismatch("a row of $(length(cells)) cells for a table of $(ncolumns(t)) columns"))
    end
    # F: for (c, x) in zip(t.columns, cells); push!(c.cells, cell(x, t.digits))
    addcells!(t, 1, cells...)
    return t
end
addcells!(::Table, ::Int) = nothing
function addcells!(t::Table, i::Int, x, rest...)
    push!(t.columns[i].cells, cell(x, t.digits))
    return addcells!(t, i + 1, rest...)
end
function addcolumn!(t::Table, name::Union{String,Symbol}, cells::All{Iterable{T},HasTLength{Int}}; align::Symbol = :right) where {T}
    if !isempty(t.columns) && length(cells) != nrows(t)
        throw(DimensionMismatch("a column of $(length(cells)) cells for a table of $(nrows(t)) rows"))
    end
    # F: [cell(x, t.digits) for x in cells]
    texts = String[]
    for x in cells
        push!(texts, cell(x, t.digits))
    end
    push!(t.columns, Column(string(name), texts, align))
    return t
end

"""
    table(x; kws...)

A dictionary as a table of its keys and values, a vector of its positions and items, a vector of named tuples by their names.
"""
function table(d::All{Keyed{K,V},Reiterable{Pair{K,V}}}; header::Tuple{String,String} = ("key", "value"), title::String = "", align::Symbol = :left, digits::Int = 5) where {K,V}        # F: kws...
    t = Table(header...; title, align, digits)
    for (k, v) in d
        addrow!(t, k, v)
    end
    return t
end
function table(v::Indexable{T}; header::Tuple{String,String} = ("", "value"), title::String = "", align::Symbol = :left, digits::Int = 5) where {T}        # F: kws...
    t = Table(header...; title, align, digits)
    for (i, x) in enumerate(v)
        addrow!(t, i, x)
    end
    return t
end
function table(rows::AbstractVector{<:NamedTuple{names}}; title::String = "", align::Symbol = :left, digits::Int = 5) where {names}        # F: kws...
    t = Table(map(string, names)...; title, align, digits)
    for row in rows
        addrow!(t, values(row)...)
    end
    return t
end

"Sort the rows by the text of a column, or by `by` of it."
function Base.sort!(t::Table, name::Union{String,Symbol}; by::Callable{Tuple{String},Any} = identity, rev::Bool = false)
    i = findfirst(c -> c.name == string(name), t.columns)
    i === nothing && throw(ArgumentError("no column $(repr(string(name))) among $(join(String[c.name for c in t.columns], ", "))"))
    order = @assume sortperm(t.columns[i].cells; by, rev)::Vector{Int}
    for c in t.columns
        permute!(c.cells, order)
    end
    return t
end

# text

# F, here and below: join((… for c in t.columns), sep)
rowtext(t::Table, i::Int, sep::String) = rstrip(join(String[padded(c, c.cells[i]) for c in t.columns], sep))
function Base.show(io::IO, t::Table)
    isempty(t.title) || println(io, t.title)
    println(io, rstrip(join(String[padded(c, c.name) for c in t.columns], "  ")))
    print(io, join(String["-"^width(c) for c in t.columns], "  "))
    for i in 1:nrows(t)
        print(io, '\n', rowtext(t, i, "  "))
    end
end

"Write the table in Markdown."
function markdown(io::IO, t::Table)
    println(io, "| ", join(String[padded(c, c.name) for c in t.columns], " | "), " |")
    println(io, "|", join(String[c.align === :left ? "---" : "---:" for c in t.columns], "|"), "|")
    for i in 1:nrows(t)
        println(io, "| ", join(String[padded(c, c.cells[i]) for c in t.columns], " | "), " |")
    end
end
quoted(s::String) = any(in(",\"\n"), s) ? string('"', replace(s, '"' => "\"\""), '"') : s
"Write the table as comma-separated values."
function csv(io::IO, t::Table)
    println(io, join(String[quoted(c.name) for c in t.columns], ","))
    for i in 1:nrows(t)
        println(io, join(String[quoted(c.cells[i]) for c in t.columns], ","))
    end
end

"A bar of `x` out of `top`, `width` characters at most."
bar(x::Float64, top::Int; width::Int = 20) = bar(x, Float64(top); width)
bar(x::Int, top::Int; width::Int = 20) = bar(Float64(x), Float64(top); width)
function bar(x::T, top::T; width::Int = 20) where {T<:FloatLike}
    n = clamp((@assume round(Int, oftype(x, width) * x / top)::Int), 0, width)        # F: width * x / top
    return "█"^n
end

# reports

"Named parts, each any value that can be shown."
struct Report
    title::String
    parts::Vector{Pair{String,String}}        # F: Pair{String,Any}, shown when the report is
end
Report(title::String) = Report(title, Pair{String,String}[])
section!(r::Report, name::String, x) = (push!(r.parts, name => x isa String ? x : sprint(show, MIME"text/plain"(), x)); r)
"The part computed by `f`; if it fails, the error's message."
function section!(f::All{Function,Callable{Tuple{},Any}}, r::Report, name::String)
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
        print(io, x)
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
