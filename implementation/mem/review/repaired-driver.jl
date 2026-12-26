# The build's driver with the review's trial repairs of the reading (REVIEW.md, 1050; OPAQUE: 1054), to show that the cause named is the cause. No proposal of the text:
# PHI: a constant that is an operand of a φ-node, an upsilon, a narrowing or a scope is walked as any other operand is
# SSA: so is an operand that is a statement's result where that result is a constant (`M.TABLE`, a call evaluated or replaced by its constant)
# CONST: a constant that an answer is replaced by (no code of it is read) is walked where the call takes the answer; a task's function so, at `Task.result`
# OPAQUE: what an opaque closure captures goes to the fields of its environment, a tuple, as in `:new` (the reading has no branch for the statement)
const SRC = read(joinpath(ENV["MEM_TREE"], "Compiler", "src", "forgotten.jl"), String)
text(name) = (a = findfirst("function $name(", SRC)[1]; SRC[a:findnext("\nend\n", SRC, a)[end]])
function patch(name, ps...)
    s = text(name)
    for p in ps; @assert count(p.first, s) == 1 "$name: $(p.first)"; s = replace(s, p); end
    Core.eval(Base.Compiler, Meta.parse(s))
end
const DO = split(get(ENV, "REPAIR", "PHI,SSA,CONST"), ',')
"PHI" in DO && patch("read_forgotten!", "        if stmt isa ReturnNode\n" => """
        if stmt isa PhiNode || stmt isa PhiCNode
            for k in 1:length(stmt.values); isassigned(stmt.values, k) && forgotten_operand!(r, stmt.values[k]); end
        elseif stmt isa UpsilonNode
            isdefined(stmt, :val) && forgotten_operand!(r, stmt.val)
        elseif stmt isa PiNode
            forgotten_operand!(r, stmt.val)
        elseif stmt isa EnterNode
            isdefined(stmt, :scope) && forgotten_operand!(r, stmt.scope)
        end
        if stmt isa ReturnNode
""")
"SSA" in DO && patch("forgotten_operand!", "(x isa SSAValue || x isa Argument" => "(x isa Argument")
if "CONST" in DO
    patch("forgotten_call!", "        x = a.answer\n" => """
        x = a.answer
        c = x isa InferenceResult ? x.result : x isa CodeInstance && use_const_api(x) ? Const(x.rettype_const) : nothing
        c isa Const && closed_walks(c.val) && forgotten_note!(r, FG_CONSTANT, c.val, typeof(c.val))
""")
    patch("closed_note_used!", "        use_const_api(item) || push!(roots, item)\n" => """
        if !use_const_api(item)
            push!(roots, item)
        elseif length(forgotten_parameters(get_ci_mi(item))) == 1
            closed_note_constant!(item.rettype_const, closed_site(Task, fieldindex(Task, :result, false), Any))
        end
""")
end
# (`patch` starts from the source: with the others, both edits in one call)
"OPAQUE" in DO && patch("read_forgotten!", "        elseif isexpr(stmt, :splatnew)\n" => """
        elseif isexpr(stmt, :new_opaque_closure)
            forgotten_made!(r, Tuple{Any[forgotten_type(r, x) for x in stmt.args[6:end]]...}, stmt.args, 6)
        elseif isexpr(stmt, :splatnew)
""")
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
