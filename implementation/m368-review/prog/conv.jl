using TraitWorld
@trait PP; struct A1 end; struct A2 end; @implement PP A1; @implement PP A2
a = Union{A1,PP}[A1()]
for (n, f) in ("convert" => () -> convert(Vector{Union{A2,PP}}, a), "construct" => () -> Vector{Union{A2,PP}}(a), "copyto" => () -> copyto!(Vector{Union{A2,PP}}(undef, 1), a),
               "to PP" => () -> convert(Vector{PP}, a), "from PP" => () -> convert(Vector{Union{A1,PP}}, PP[A1()]), "append" => () -> append!(Union{A2,PP}[], a), "vcat" => () -> vcat(a, Union{A2,PP}[A2()]))
    println(n, ": ", try typeof(f()) catch e; bt = catch_backtrace(); println(first(sprint(showerror, e, bt), 700)); typeof(e) end)
end
