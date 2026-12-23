# E-945: the trait layer of TOML's printer (rule 20's `TraitPkg`)
# (the trait in a package of its own: in the module that declares it, a call at a box is read through every member, and the tree's recursion ends the pass)
module TraitTOMLValue
using TraitWorld
@warn_not_fully_typed @trait_module surface = Main.Tier
export Value, Options, printvalue, is_table, is_array_of_tables, is_inline, print_blocks, print_table, print_toml_escaped, printkey

"How a tree is printed: keys sorted by `less` or in the tables' own order; the tables of `inline` on one line."
struct Options
    sorted::Bool
    less::Dynamic{Callable{Tuple{String, String}, Bool}}
    inline::IdSet{Any}
end

"A value TOML has a syntax for."
@trait Value begin
    printvalue(io::IO, value::Value, sorted::Bool)::Nothing
    is_table(value::Value)::Bool = false
    is_array_of_tables(value::Value)::Bool = false
    is_inline(value::Value, o::Options)::Bool = false
    # the blocks `[ks]` or `[[ks]]` of a table or an array of tables; whether the next block is the first
    print_blocks(io::IO, value::Value, ks::Vector{String}, indent::Int, first_block::Bool, o::Options)::Bool = first_block
    print_table(io::IO, value::Value, ks::Vector{String}, indent::Int, first_block::Bool, o::Options)::Nothing = throw(ErrorException("array should contain only tables"))
end

function print_toml_escaped(io::IO, s::String)::Nothing
    for c in s
        if !isvalid(c)
            throw(ErrorException("TOML print: invalid character $(repr(c)) encountered when printing string"))
        end
        if c == '\b'
            print(io, '\\', 'b')
        elseif c == '\t'
            print(io, '\\', 't')
        elseif c == '\n'
            print(io, '\\', 'n')
        elseif c == '\f'
            print(io, '\\', 'f')
        elseif c == '\r'
            print(io, '\\', 'r')
        elseif c == '"'
            print(io, '\\', '"')
        elseif c == '\\'
            print(io, "\\", '\\')
        elseif iscntrl(c)
            print(io, "\\u")
            print(io, string(UInt32(c), base=16, pad=4))
        else
            print(io, c)
        end
    end
end

########
# Keys #
########

isvalid_barekey_char(c::Char) = 'a' <= c <= 'z' || 'A' <= c <= 'Z' || '0' <= c <= '9' || c == '-' || c == '_'
function isbare(k::String)
    for c in k
        isvalid_barekey_char(c) || return false
    end
    return true
end

function printkey(io::IO, keys::Vector{String})::Nothing
    for i in 1:length(keys)
        k = keys[i]
        i != 1 && print(io, ".")
        if length(k) == 0
            # empty key
            print(io, "\"\"")
        elseif !isbare(k)
            # quoted key
            print(io, "\"")
            print_toml_escaped(io, k)
            print(io, "\"")
        else
            print(io, k)
        end
    end
end

##########
# Values #
##########

@implement Value Base.TOML.DateTime begin
    function printvalue(io, value, sorted)
        printvalue(io, value.date, sorted)
        print(io, "T")
        printvalue(io, value.time, sorted)
        print(io, "Z")
    end
end

@implement Value Base.TOML.Time begin
    function printvalue(io, value, sorted)
        print(io, string(value.hour, pad=2))
        print(io, ":")
        print(io, string(value.minute, pad=2))
        print(io, ":")
        print(io, string(value.second, pad=2))
        if value.ms != 0
            print(io, ".")
            print(io, string(value.ms, pad=3))
        end
    end
end

@implement Value Base.TOML.Date begin
    function printvalue(io, value, sorted)
        print(io, string(value.year, pad=4))
        print(io, "-")
        print(io, string(value.month, pad=2))
        print(io, "-")
        print(io, string(value.day, pad=2))
    end
end

@implement Value Bool begin
    printvalue(io, value, sorted) = print(io, value ? "true" : "false")
end

@implement Value Signed begin
    printvalue(io, value, sorted) = show(io, value)
end
@implement Value Unsigned begin
    # unsigned integers are printed as hex
    function printvalue(io, value, sorted)
        n = 2 * ndigits(value, base=256)
        print(io, "0x", string(value, base=16, pad=n))
        return
    end
end

@implement Value Float64 begin # TOML specifies IEEE 754 binary64 for float
    function printvalue(io, value, sorted)
        if isnan(value)
            print(io, "nan")
        elseif isinf(value)
            print(io, value > 0 ? "+inf" : "-inf")
        else
            print(io, value)
        end
    end
end

@implement Value AbstractString begin
    function printvalue(io, value, sorted)
        s = String(value)
        qmark = contains(s, "\n") ? "\"\"\"" : "\""
        print(io, qmark)
        print_toml_escaped(io, s)
        print(io, qmark)
    end
end
end

module TraitTOML
using TraitWorld
using ..TraitTOMLValue
import ..TraitTOMLValue: printvalue, is_table, is_array_of_tables, is_inline, print_blocks, print_table
@warn_not_fully_typed @trait_module surface = Main.Tier
export List, Table, Inline, print_toml, print_inline_table

is_tabular(value::Value)::Bool = is_table(value) || is_array_of_tables(value)

"An array."
struct List
    values::Vector{Dynamic{Value}}
end

"A table: its keys in order, and their values."
struct Table
    names::Vector{String}
    map::Dict{String, Dynamic{Value}}
end

@implement Value List begin
    function printvalue(io, value, sorted)
        print(io, "[")
        first = true
        for x in value.values
            first || print(io, ", ")
            first = false
            printvalue(io, x, sorted)
        end
        print(io, "]")
    end
    function is_array_of_tables(value)
        for v in value.values
            is_table(v) || return false
        end
        return length(value.values) > 0
    end
    function print_blocks(io, value, ks, indent, first_block, o)
        for v in value.values
            first_block || println(io)
            first_block = false
            print(io, ' '^4indent)
            print(io, "[[")
            printkey(io, ks)
            print(io, "]]\n")
            print_table(io, v, ks, indent + 1, true, o)
        end
        return first_block
    end
end

"A value printed on its key's line, a table too."
struct Inline
    value::Dynamic{Value}
end
@implement Value Inline begin
    printvalue(io, x, sorted) = printvalue(io, x.value, sorted)
end

##########
# Tables #
##########

function print_inline_table(io::IO, value::Table, sorted::Bool)::Nothing
    vkeys = sorted ? sort(value.names) : value.names
    print(io, "{")
    for i in 1:length(vkeys)
        k = vkeys[i]
        i != 1 && print(io, ", ")
        printkey(io, [k])
        print(io, " = ")
        printvalue(io, value.map[k], sorted)
    end
    print(io, "}")
end

@implement Value Table begin
    printvalue(io, value, sorted) = print_inline_table(io, value, sorted)
    is_table(value) = true
    is_inline(value, o) = value in o.inline
    function print_blocks(io, value, ks, indent, first_block, o)
        vs = values(value.map)
        header = isempty(vs)
        for v in vs
            header |= !is_tabular(v) || is_inline(v, o)
        end
        if header
            # print table
            first_block || println(io)
            first_block = false
            print(io, ' '^4indent)
            print(io, "[")
            printkey(io, ks)
            print(io, "]\n")
        end
        print_table(io, value, ks, indent + header, header, o)
        return first_block
    end
    function print_table(io, a, ks, indent, first_block, o)
        if is_inline(a, o)
            print_inline_table(io, a, o.sorted)
            return
        end
        akeys = o.sorted ? sort(a.names; lt = o.less) : a.names

        # First print non-tabular entries
        for key in akeys
            value = a.map[key]
            if is_tabular(value) && !is_inline(value, o)
                continue
            end
            print(io, ' '^4max(0, indent - 1))
            printkey(io, [key])
            print(io, " = ") # print separator
            printvalue(io, value, o.sorted)
            print(io, "\n")  # new line?
            first_block = false
        end

        for key in akeys
            value = a.map[key]
            if is_tabular(value) && !is_inline(value, o)
                push!(ks, key)
                first_block = print_blocks(io, value, ks, indent, first_block, o)
                pop!(ks)
            end
        end
    end
end

#######
# API #
#######

# (a box made once: the default `= isless` is boxed inside the keyword method, and the check stops there)
const BY_NAME = Dynamic{Callable{Tuple{String, String}, Bool}}(isless)
"Print a table as a TOML document."
function print_toml(io::IO, a::Table; sorted::Bool = false, less::Callable{Tuple{String, String}, Bool} = BY_NAME, inline::IdSet{Any} = IdSet{Any}())::Nothing
    print_table(io, a, String[], 0, true, Options(sorted, less, inline))
end
end
