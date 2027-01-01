# (d) one figure of the columns with gaps
using CairoMakie, Statistics
#--- work
day = collect(1:200)
x = [i % 11 == 0 ? missing : mod(7i, 40) for i in day]
y = [i % 13 == 0 ? missing : 15 + mod(3i, 20) / 2 for i in day]
site = [("north", "south", "east")[mod1(i, 3)] for i in day]
fig = Figure()
ax = Axis(fig[1, 1]; title = "temp", xlabel = "day")
lines!(ax, day, y; label = "temp")
scatter!(ax, day, x; label = "count")
axislegend(ax)
hist(fig[1, 2], collect(skipmissing(x)); bins = 8)
means = [mean(skipmissing(x[site .== s])) for s in ("north", "south", "east")]
barplot(fig[2, 1], 1:3, means; axis = (xticks = (1:3, ["north", "south", "east"]),))
save(joinpath(ENV["SCR"], "fig.png"), fig)
