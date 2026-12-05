# W-169 (E-554): the forks' interactive session (forks/scripts/session.jl), one phase per REPL input, each result
# displayed as the REPL displays it. W169_DATA: the data directory.
const D = ENV["W169_DATA"]
#@ imports
using CSV, DataFrames, Statistics, Dates
#@ read
tmp = tempname(); nothing
df = CSV.read(joinpath(D, "people.csv"), DataFrame);
#@ show
display(df)
#@ describe
display(describe(df))
#@ select_filter
sub = subset(select(df, :id, :city, :income), :income => ByRow(x -> !ismissing(x) && x > 5e4)); display(sub)
#@ sort
display(sort(df, [:city, :income], rev = [false, true]))
#@ groupby_combine
display(combine(groupby(df, :city), :income => mean ∘ skipmissing => :mean_income, nrow))
#@ user_function
display(transform(df, [:age, :income] => ByRow((a, i) -> coalesce(i, 0.0) / max(coalesce(a, 1), 1)) => :ratio))
#@ join
display(innerjoin(df, CSV.read(joinpath(D, "orders.csv"), DataFrame), on = :id))
#@ add_column
df.income_k = df.income ./ 1000;
#@ write
display(CSV.write(tmp, df))
#@ 2_read_show
s2 = CSV.read(joinpath(D, "sensors.csv"), DataFrame); display(s2)
#@ 2_describe
display(describe(s2))
#@ 2_sort
display(sort(s2, [:tag, :s1]))
#@ 2_groupby_combine
display(combine(groupby(s2, :tag), :s1 => mean ∘ skipmissing => :m1, :s2 => maximum ∘ skipmissing => :x2, nrow))
#@ 3_using
using InlineStrings
#@ 3_read_show
df3 = CSV.read(joinpath(D, "people.csv"), DataFrame; stringtype = String15); display(df3)
#@ 3_describe
display(describe(df3))
#@ 3_groupby_combine
display(combine(groupby(df3, :city), :income => mean ∘ skipmissing => :mean_income, nrow))
