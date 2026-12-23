module FOwnQ; using TraitWorld, FTypes; @trait Q9; @implement Q9 Bx{T} where {T<:R}; @implement R Bx{T} where {T<:R}; @implement Q Q9; end
