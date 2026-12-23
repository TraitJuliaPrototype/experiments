module SM
using TraitWorld
export Q, R, X, PH, BV, EM, GW, SD
@trait Q; @trait R; @trait X
struct PH{T} end; struct BV end; struct EM end; struct GW end; struct SD <: Q end
@implement X BV; @implement R BV; @implement Q EM; @implement Q GW; @implement Q SD; @implement R SD
end
