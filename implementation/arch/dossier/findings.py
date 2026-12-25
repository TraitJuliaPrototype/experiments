#!/usr/bin/env python3
"""Findings per mechanism: findings.py <writeup/record/findings.md>. The assignment is by hand, from reading each row's first sentences (2026-12-25); a finding that
concerns two mechanisms is listed at both. `stages`: the stage directories the merged or pending rows of these findings name. Counted: numbered IDs only."""
import re, sys
M = {
"sets in the type system": "424 433 440-441 443 465 467-469 471-472 500 511-514 523-525 527 529 557-559 622 626",
"order of methods at sets, ambiguity": "475-477 496 498 505 520-522 533 549-556 583 595-596 598 608-609 679 713 926",
"memberships: declared, activated, ended": "368 402 432 442 466 470 478-479 495 497 543 597 616-617 800 934 936-937",
"absences, dropped methods, final cells": "317 338 420 501-502 510 526 528 539-541 560-561 572-574 579-580 620-621 623 625 627 750 930-933 935 941-942",
"member check (first use, the queue)": "331 336-337 342-343 347-348 351-353 357 359-361 364-367 369 384 390 392-393 400-401 430 435-436 438-439 460 494",
"waits, interrupts, leases": "391 437 461 490-493 515-519 530-532",
"closed build: members counted in rounds": "569-570 610-613 643-644 646 648-649 764-766 943-948 951-953 955",
"program's check, its kept answers, verifier": "589 645 752 760 796-798 847 860-862 864 869 871 904 907 950 954 957",
"bounds engine (library)": "319-330 332-333 339-341 344-346 349-350 354-356 370-374 380-383 385-386 410-423 425 427-428 450-456 480-487 489 544-548 567-568 571 575-578 584-588 592-594 600-606 614-615 618 630-639 641 651-659 662-664 671-674 680 700-703 710 714-715 717 728-732 740 753-755 777-783 781 901 905 909-912 914 916-925 927-929",
"present package check (library)": "363 403 488 506",
"declared results and operations, Base's declarations": "607 640-642 666 678 690-694 704 711-712 716 725-727 756 776 811 819 881-895 922 928",
"recursion and the order of inference": "660-661 675 681-685 733 759 845-846 848-850",
"trimmed and quick output, printing": "734 737-739 741 758 761-763 775 791-795 801-808 810 812-818 820-822 825-833",
"reports, warnings": "598 665 667-669 677 715 720-723 737-738 742-743 747 847",
"plain Julia has it too": "461 491 499 534 542 590 676 739 745 940",
}
T = open(sys.argv[1]).read(); rows = [r for r in T.splitlines() if r.startswith("|")]
def ids(s):
    o = set()
    for p in s.split():
        a, _, b = p.partition("-"); o.update(range(int(a), int(b or a) + 1))
    return o
def rowids(r):
    c = r.split("|")[1]; o = set()
    for a, b in re.findall(r"(?<![-\w])(\d{3})(?: to (\d{3}))?", c): o.update(range(int(a), int(b or a) + 1))
    return o
idx = {}
sec = None; where = {}
for l in T.splitlines():
    if l.startswith("## "): sec = l[3:].split(".")[0]
    if l.startswith("|"):
        for i in rowids(l): idx.setdefault(i, []).append(l); where.setdefault(i, set()).add(sec)
known = set(idx); used = set().union(*map(ids, M.values()))
print("| mechanism | findings | of them fixed on a branch or merged (§2, §2b) | stages named in those rows |\n|---|---|---|---|")
for m, s in M.items():
    I = ids(s) & known; f = {i for i in I if where[i] & {"2", "2b"}}
    st = sorted({x for i in f for l in idx[i] if re.match(r"\|", l) for x in re.findall(r"implementation/([\w]+)", l) if not x.endswith("review") and x not in ("gates", "test", "src")})
    print(f"| {m} | {len(I)} | {len(f)} | {', '.join(st)} |")
print(f"\n{len(known)} numbered findings in the list, {len(known - used)} not assigned: {sorted(known - used)}")
