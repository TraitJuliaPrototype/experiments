Cells: methods / instances. `work`: made by the workload; `load`: present after the `using` lines.

## work

| | all | atunion | option | union | typeonly | Any | abstract | unionall |
|---|---|---|---|---|---|---|---|---|
| cache-a_script, Base+stdlib | 144 / 568 | 54 / 162 | 53 / 147 | 11 / 15 | 23 / 58 | 5 / 11 | 15 / 15 | 23 / 42 |
| cache-a_script, packages | 9 / 10 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| cache-c_stats, Base+stdlib | 234 / 947 | 70 / 164 | 70 / 164 | 0 / 0 | 31 / 79 | 4 / 10 | 7 / 9 | 1 / 4 |
| cache-c_stats, packages | 37 / 73 | 6 / 8 | 6 / 8 | 0 / 0 | 2 / 3 | 1 / 1 | 0 / 0 | 0 / 0 |
| nocache-a_script, Base+stdlib | 144 / 568 | 54 / 162 | 53 / 147 | 11 / 15 | 23 / 58 | 5 / 11 | 15 / 15 | 23 / 42 |
| nocache-a_script, packages | 9 / 10 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| nocache-b_dataframes, Base+stdlib | 263 / 2758 | 66 / 281 | 66 / 258 | 20 / 23 | 30 / 112 | 26 / 85 | 49 / 92 | 45 / 174 |
| nocache-b_dataframes, packages | 96 / 176 | 10 / 13 | 10 / 12 | 1 / 1 | 3 / 5 | 0 / 0 | 0 / 0 | 0 / 0 |
| nocache-c_stats, Base+stdlib | 234 / 947 | 70 / 164 | 70 / 164 | 0 / 0 | 31 / 79 | 4 / 10 | 7 / 9 | 1 / 4 |
| nocache-c_stats, packages | 37 / 73 | 6 / 8 | 6 / 8 | 0 / 0 | 2 / 3 | 1 / 1 | 0 / 0 | 0 / 0 |

## load

| | all | atunion | option | union | typeonly | Any | abstract | unionall |
|---|---|---|---|---|---|---|---|---|
| cache-a_script, Base+stdlib | 1054 / 9862 | 78 / 635 | 42 / 230 | 68 / 405 | 33 / 198 | 131 / 375 | 81 / 456 | 56 / 153 |
| cache-a_script, packages | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| cache-c_stats, Base+stdlib | 1056 / 9906 | 78 / 638 | 42 / 230 | 68 / 408 | 33 / 198 | 131 / 377 | 81 / 456 | 59 / 156 |
| cache-c_stats, packages | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| nocache-a_script, Base+stdlib | 1054 / 9858 | 78 / 632 | 42 / 230 | 68 / 402 | 33 / 197 | 131 / 375 | 81 / 453 | 56 / 153 |
| nocache-a_script, packages | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| nocache-b_dataframes, Base+stdlib | 1087 / 11261 | 85 / 716 | 50 / 307 | 70 / 409 | 37 / 237 | 134 / 409 | 91 / 544 | 56 / 164 |
| nocache-b_dataframes, packages | 23 / 72 | 6 / 18 | 6 / 18 | 0 / 0 | 3 / 6 | 0 / 0 | 0 / 0 | 0 / 0 |
| nocache-c_stats, Base+stdlib | 1059 / 9960 | 79 / 633 | 43 / 231 | 68 / 402 | 34 / 198 | 131 / 382 | 81 / 460 | 56 / 153 |
| nocache-c_stats, packages | 1 / 1 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |

## by package: methods at a union / methods with a named variable (work, nocache)

- nocache-a_script: Base 49/135, Core 5/8
- nocache-b_dataframes: Base 60/238, Core 6/12, DataFrames 4/23, DataStrings 3/3, DataAPI 1/1, Missings 1/1, CSV 1/28
- nocache-c_stats: Base 64/213, Core 6/6, StatsBase 5/29, Missings 1/2
