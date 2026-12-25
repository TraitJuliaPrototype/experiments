# every entry of TableCore that names a type, run as a session runs it
using TraitTables, TraitCSV; const C = TraitTables.TableCore
for T in Any[Int, Float64, String, Missing, Union{Missing,Int}, Union{Missing,Vector{Int}}, Vector{Int}, Any, Union{Int,String}, Complex{Float64}, Union{}]; println(T, " => ", C.typetext(T)); end
t = TraitTables.table("a" => Union{Missing,Float64}[1.0, missing], "b" => [1, 2], "c" => ["x", "y"], "d" => Any[1, "a"])
show(stdout, MIME"text/plain"(), t); println(); println(schema(t)); show(stdout, MIME"text/plain"(), schema(t)); println()
try; describe(t) |> println; catch e; println("ERROR ", first(sprint(showerror, e), 200)); end
