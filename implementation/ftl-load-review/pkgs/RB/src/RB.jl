# RB: compiled without RA. Calls at RD's sets, through a container typed by the set (an abstract argument).
module RB
using RD
useg(v::Vector{RD.RX}) = RD.g(v[1])
usek(v::Vector{RD.RY}) = RD.k(v[1])
precompile(useg, (Vector{RD.RX},))
precompile(usek, (Vector{RD.RY},))
end
