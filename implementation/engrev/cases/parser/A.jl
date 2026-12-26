# ../../user/parser2.jl as a package
module A
using TraitWorld
@enforce_fully_typed @trait_module
# a parser: tokens and a recursive descent of arithmetic and settings, in the style of Rust's FromStr / Peekable
export Token, tokenize, evaluate, parse_settings, ParseFault, FromText, fromtext, field
struct ParseFault <: Exception
    what::String
    at::Int
end
Base.showerror(io::IO, e::ParseFault)::Nothing = print(io, "parse fault at ", e.at, ": ", e.what)
@enum Kind NUMBER NAME OP OPEN CLOSE
struct Token
    kind::Kind
    text::String
    at::Int
end
function tokenize(s::String)::Vector{Token}
    out = Token[]
    i = firstindex(s)
    while i <= lastindex(s)
        c = s[i]
        if isspace(c)
            i = nextind(s, i)
        elseif isdigit(c)
            j = i
            while j <= lastindex(s) && (isdigit(s[j]) || s[j] == '.')
                j = nextind(s, j)
            end
            push!(out, Token(NUMBER, s[i:prevind(s, j)], i))
            i = j
        elseif isletter(c)
            k = findnext(!isletter, s, i)
            j = k === nothing ? lastindex(s) + 1 : k
            push!(out, Token(NAME, s[i:prevind(s, j)], i))
            i = j
        elseif c in "+-*/^"
            push!(out, Token(OP, string(c), i))
            i = nextind(s, i)
        elseif c == '(' || c == ')'
            push!(out, Token(c == '(' ? OPEN : CLOSE, string(c), i))
            i = nextind(s, i)
        else
            throw(ParseFault("unexpected '$c'", i))
        end
    end
    return out
end
mutable struct Cursor
    tokens::Vector{Token}
    at::Int
end
peek_(c::Cursor)::Union{Nothing,Token} = c.at > length(c.tokens) ? nothing : c.tokens[c.at]
const PRECEDENCE = Dict("+" => 1, "-" => 1, "*" => 2, "/" => 2, "^" => 3)
function expression(c::Cursor, vars::Dict{String,Float64}, least::Int)::Float64
    x = atom(c, vars)
    while true
        t = peek_(c)
        (t === nothing || t.kind != OP) && return x
        p = PRECEDENCE[t.text]
        p < least && return x
        c.at += 1
        y = expression(c, vars, p + 1)
        x = t.text == "+" ? x + y : t.text == "-" ? x - y : t.text == "*" ? x * y : t.text == "/" ? x / y : x^y
    end
end
function atom(c::Cursor, vars::Dict{String,Float64})::Float64
    t = peek_(c)
    t === nothing && throw(ParseFault("unexpected end", 0))
    c.at += 1
    if t.kind == NUMBER
        return parse(Float64, t.text)
    elseif t.kind == NAME
        haskey(vars, t.text) || throw(ParseFault("unknown name $(t.text)", t.at))
        return vars[t.text]
    elseif t.kind == OPEN
        x = expression(c, vars, 1)
        u = peek_(c)
        (u !== nothing && u.kind == CLOSE) || throw(ParseFault("missing )", t.at))
        c.at += 1
        return x
    end
    throw(ParseFault("unexpected $(t.text)", t.at))
end
function evaluate(s::String, vars::Dict{String,Float64} = Dict{String,Float64}())::Float64
    c = Cursor(tokenize(s), 1)
    x = expression(c, vars, 1)
    c.at > length(c.tokens) || throw(ParseFault("trailing input", c.tokens[c.at].at))
    return x
end
@trait FromText begin
    fromtext(::Type{Self}, s::String)::Union{Nothing,Self}
end
fromtext(::Type{Int}, s::String)::Union{Nothing,Int} = tryparse(Int, s)
fromtext(::Type{Float64}, s::String)::Union{Nothing,Float64} = tryparse(Float64, s)
fromtext(::Type{String}, s::String)::Union{Nothing,String} = s
@implement FromText Int
@implement FromText Float64
@implement FromText String
function parse_settings(text::String)::Dict{String,String}
    out = Dict{String,String}()
    for (n, line) in enumerate(split(text, '\n'))
        l = strip(first(split(line, '#')))
        isempty(l) && continue
        kv = split(l, '='; limit = 2)
        length(kv) == 2 || throw(ParseFault("no '=' in line", n))
        out[strip(kv[1])] = strip(kv[2])
    end
    return out
end
function field(d::Dict{String,String}, key::String, default::T)::T where {T<:FromText}
    haskey(d, key) || return default
    x = fromtext(T, d[key])
    x === nothing && throw(ParseFault("cannot read $key as $T", 0))
    return x
end

end
