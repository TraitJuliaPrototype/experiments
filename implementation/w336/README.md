# w336: a member at a composite position of a method's signature, and a failure's wider cache entries (open issues 336, 337; E-687 to E-689)

A priority stage for [open issues 336 and 337](../../../writeup/open-issues.md#5-implementation-and-measurements), found
by [the review of stage w316](../../../writeup/reviews/2026-12-20-w316.md) (F1, F2; E-680): two wrong results of one
family. A member whose check failed returned its own result (`1.5` from `gsz`, declared `::Int`) through a path where
the member hook was never asked.

STATUS-PLACEHOLDER
