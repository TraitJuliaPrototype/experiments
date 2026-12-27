# The border to plain packages: DataFrames, Tables.jl's readers and CSV.write take a table with gaps; a column of theirs comes back; what a bare Vector{Option{T}} does in a DataFrame.
using TraitTables, TraitCSV, Tables, Test
import DataFrames as DF, CSV
using DataFrames: DataFrame
struct Visit; group::String; hour::Int; conc::Option{Float64}; end
t = TraitCSV.parse("group,hour,conc\nhigh,1,2.5\nlow,2,\nhigh,3,4.5\n")
s = TraitCSV.parse("group,hour,conc\nhigh,1,2.5\nlow,2,\nhigh,3,4.5\n", Visit)
@show typeof(t) typeof(s) typeof(t.conc)
@testset "border" begin
  for x in (t, s)
    d = DataFrame(x)
    @test eltype(d.conc) == Union{Missing,Float64} && isequal(d.conc, [2.5, missing, 4.5]) && d.hour isa Vector{Int}
    @test isequal(DF.dropmissing(d).conc, [2.5, 4.5]) && DF.combine(DF.groupby(d, :group), :conc => (c -> sum(skipmissing(c))) => :s).s == [7.0, 0.0]
    @test Tables.schema(Tables.columns(x)).types[3] == Union{Missing,Float64} && isequal(Tables.columntable(x).conc, [2.5, missing, 4.5]) && length(Tables.rowtable(x)) == 3
  end
  d = DataFrame(t)
  addcolumn!(t, "back", d.conc)
  @test eltype(t["back"]) == Option{Float64} && isequal(t["back"], t.conc)
  io = IOBuffer(); CSV.write(io, s); @test String(take!(io)) == "group,hour,conc\nhigh,1,2.5\nlow,2,\nhigh,3,4.5\n"
  bare = DataFrame(c = s.conc)
  @test eltype(bare.c) == Option{Float64}
  println("a bare column in a DataFrame: dropmissing keeps ", DF.nrow(DF.dropmissing(bare)), " of 3 rows, describe counts nmissing ", DF.describe(bare).nmissing[1])
  @test DF.dropmissing(DataFrame(c = coalesce.(s.conc, missing))).c == [2.5, 4.5]      # the conversion the page names
end
