# chosen twins of ordinary.jl as rows of the corpus: julia mkrows.jl   (the rows CF1 …; `off`: the present check's expected failures)
const C = Dict{String,Any}()
c(n, want, body, calls...; dep = "", k...) = C[n] = (; want, body, calls, dep)
long(l) = (m = match(r"^((?:@inline )?[\w.!]+\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
longs(s) = join(long.(split(s, '\n')), "\n")
include("ordinary.jl")
const ROWS = ["N:value-used" => "a function called for its effect: its result is dropped", "N:compiled" => "the same through the wrapper", "N:other-result/wrong" => "a function's result that is not the one stated",
    "N:used-as-value/wrong" => "the dropped result used as a value", "I:parametric-stated" => "another package's type made by Julia's implicit constructor", "I:bounded" => "the same, its variable bounded",
    "I:convert-open/wrong" => "the same, an argument that may not convert to its field's type", "O:findfirst" => "`findfirst(isequal(x), v)`", "O:field-twice" => "a test of a field that no code can write says what the next read gives",
    "O:field-twice/wrong" => "the same, the branches swapped", "O:mutable-field-twice/wrong" => "the same at a field that code can write", "O:field-reassigned-between/wrong" => "the same, the variable assigned between the read and the test",
    "O:field-isnothing-concrete" => "the same by `isnothing`, at known types", "O:two-vars-same" => "a method that names one variable at two places", "O:two-vars-none/wrong" => "the same where no other method takes the call",
    "O:setindex-union" => "`setindex!` at a `Dict` of a union", "O:kw-open" => "a keyword given a value that may be `nothing`", "T:tryparse-vector" => "an operation at the type, at a variable bounded by the trait",
    "T:tryparse/wrong" => "the same, its result taken for a member", "W:take" => "a call given the wrapper of a value known by its trait", "W:total/wrong" => "the same, wrong at a member",
    "W:one-type/wrong" => "two such wrappers taken for one type", "W:method/wrong" => "a method at one member's wrapper alone", "W:one-type-value/wrong" => "two values of type `Any` taken for one type",
    "O:get!-answer/wrong" => "code given to Julia's code, one of its answers no method there takes",
    "O:two-vars-first/wrong" => "a method that names one variable at two places, wrong there", "O:logs" => "`@info` in a checked package"]
const OFF = isfile("off.txt") ? Set(readlines("off.txt")) : Set{String}()
for (i, (n, way)) in enumerate(ROWS)
    q = C[n]; id = "CF$i"; M = "N_$id"; pass = q.want === :pass
    dep = isempty(q.dep) ? "" : "module $(M)W\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$(longs(q.dep))\nend\n"
    open("../must-refuse/rows/cf$(lpad(i, 2, '0'))_$(pass ? "pass" : "refuse").jl", "w") do io
        print(io, "# $id (chk4): $way\n(id = \"$id\", way = $(repr(way)), finding = \"chk4\", expect = :$(q.want),$(id in OFF ? " deviation = \"T-247\"," : "")\n package = raw\"\"\"\n",
            dep, "module $M\nusing TraitWorld\n", isempty(dep) ? "" : "using ..$(M)W; const D = $(M)W\n", "@enforce_fully_typed @trait_module\n", longs(q.body), "\nend\n\"\"\",\n check = (:holds, raw\"\"\"try; ",
            join(("Core.eval($M, :($x))" for x in q.calls), "; "), "; true; catch; false; end\"\"\"))\n")
    end
    println("| $id | $way | ", pass ? "pass" : "refuse", id in OFF ? "; T-247's expected failure (the present check)" : "", " | stage chk4 (`../chk4`) |")
end
