module SF
using TraitWorld, SM
export f1, f2, f3, f4, f5, f6, u1, u2, u3, u4, u5, u6, d1, d2, d3, d4, d5, d6
f1(::Q) = :q; f1(::R) = :r                                        # ordered once R joins Q
f2(::PH{T}) where {T>:Q} = :q; f2(::PH{T}) where {T>:R} = :r      # at lower bounds
f3(::Q) = :q                                                      # SG adds Union{Q,EM}
f4(::Vector{<:Q}) = :q; f4(::Vector{<:R}) = :r
f5(::Union{Q,EM}) = :u                                            # SG adds Q
f6(::R, ::R) = :rr                                                # SG adds (Union{EM,R}, SD)
for i in 1:6
    f, u, d = Symbol(:f, i), Symbol(:u, i), Symbol(:d, i)
    @eval $u(x...) = $f(x...); @eval $d(r::Vector{Any}) = $f(r...)
end
t(f, x...) = try f(x...) catch e; e isa MethodError || rethrow() end
for (u, d, x) in ((u1, d1, (BV(),)), (u2, d2, (PH{Any}(),)), (u3, d3, (EM(),)), (u4, d4, (BV[],)), (u5, d5, (EM(),)), (u6, d6, (BV(), SD())))
    t(u, x...); t(d, Any[x...]); precompile(u, map(typeof, x)); precompile(d, (Vector{Any},))
end
end
