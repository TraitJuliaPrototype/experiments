# chk1, gate n252: a later plain package whose method of the function handed on breaks its declaration
module BLateOwn
import BGive
struct My; x::Int; end
BGive.good(x::My) = x.x
end
