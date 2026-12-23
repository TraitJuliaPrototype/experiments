# a closure in a `do` block of `get!`, called at a new key each time: does each call infer again?
module NC
mutable struct St; sink::Any; given::IdDict{Any,Tuple{Vector{Any},Vector{Any}}}; end
function noting(f, st::St); prev = st.sink; R = st.sink = Any[]; try return f(), R finally st.sink = prev end; end
fill!(out::Vector{Any}, st::St, @nospecialize(t), d::Int) = (d > 8 || push!(out, t); nothing)
function given(st::St, @nospecialize(t))
    h = get!(st.given, t) do
        noting(st) do
            out = Any[]
            fill!(out, st, t, 0)
            out
        end
    end::Tuple{Vector{Any},Vector{Any}}
    return h[1]
end
end
st = NC.St(nothing, IdDict{Any,Tuple{Vector{Any},Vector{Any}}}())
ks = Any[Val{i} for i in 1:300]
for k in ks[1:100]; NC.given(st, k); end
println("100 new keys: ", round(1e6 * @elapsed(for k in ks[101:200]; NC.given(st, k); end) / 100; digits = 1), " us each; again ",
    round(1e6 * @elapsed(for k in ks[201:300]; NC.given(st, k); end) / 100; digits = 1), " us each")
