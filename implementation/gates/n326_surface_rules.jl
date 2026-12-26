# project: TraitWorld
# Gate (E-997, findings 584 and 1017; traits §14.2): the rules of a module's surface are asked at its end whichever engine checks its entries:
# a declaration built from declared types (rule 6), the fields of the exported types (rule 8), `no_pirates` (rule 12). A declared result (rule 5)
# is asked by the present check alone (finding 584): with the bounds engine compiled in the module passes, which this gate holds until it is decided.
using TraitWorld
root(e) = (while e isa LoadError; e = e.error; end; sprint(showerror, e))
at_end(name, body; opts = "") = try
    include_string(Main, "module $name\nusing TraitWorld\n@enforce_fully_typed @trait_module$opts\n$body\nend"); "" catch e; root(e) end
@assert at_end(:S0, "export e, S\nstruct S; x::Int; end\ne(x::S)::Int = x.x") == "" "a fully typed surface passes"
for (rule, name, body, opts) in [("rule 6: @declare e(::Integer)", :S2, "export e\n@declare e(::Integer)::Int", ""),
                                 ("rule 8: field `x::Integer`", :S3, "export S\nstruct S; x::Integer; end", ""),
                                 ("rule 8: field `y::Real`", :S4, "export S\nstruct P; y::Real; end\nstruct S; x::P; end", ""),
                                 ("rule 12", :S5, "export e\ne(x::Int)::Int = x", " no_pirates = false")]
    @assert occursin(rule, at_end(name, body; opts)) rule
end
r5 = at_end(:S6, "export e\ne(x::Int) = x")
@assert TraitWorld._BOUNDS_COMPILED ? r5 == "" : occursin("rule 5: e(::Int64)", r5) && occursin("write `e(x::Int64)::Int64`", r5) "rule 5"
println("n326_surface_rules: OK")
