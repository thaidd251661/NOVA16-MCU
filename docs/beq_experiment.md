# BEQ fast compare experiment
Equality of forwarded EX operands replaces SUB/Z for branch resolution; ports, ISA, pipeline stages and redirect cycle unchanged. Promote only after clean regression and favorable same-seed PPA. DE2 NOT RUN.

## Decision: selected
Run #12 baseline vs run #14 comparator: 126/126 PASS both, zero compiler warnings/errors. CLA 36.63→47.15 MHz; RCA 35.95→42.38 MHz; both below 50 MHz. See ppa.md and results/evidence/run14. No opcode or port changes.
