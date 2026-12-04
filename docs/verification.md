# TV4 — Verification
1. Sequential independent ISA oracle: scripts/isa_model.py (12 directed cases, encoding limits and PC wrap). Actual local run from TV1 zip: all 12 passed, not HDL.
2. tb_tv1: RF, bypass, R0, memory address 0/255 and reset retention, ROM, GPIO hold/reset.
3. tb_alu: 8x8 edge pairs + 10,000 seeded pseudorandom pairs; 20,128 direct adder vectors (both carry-ins), 80,512 ALU operation vectors (8 op values), each checked against independent arithmetic for both backends incl flags.
4. gen_regression.py: 12 baseline, 9 added directed (including PC wrap and sensor demo), 32 seeded random cases = 53 total. Each run compares all 8 RF and 256 memory words + GPIO, halted and side-effect suppression. Run two configurations (106 HDL cases). Check smoke exact one stall, no-false-stall, R0, taken/not-taken, LD→ST/OUT and LD→BEQ. Capture VCD and logs; watchdog 1000 cycles.
5. Run bash scripts/run_tests.sh; fail on any FAIL or missing PASS. A missing simulator is NOT RUN, not a pass. Local environment currently has no Icarus.
 
Review note: no generated logs are asserted to be HDL until CI/actual simulator executes. Random tests are reproducible, not exhaustive. Design-level reasoning does not substitute for RTL compile and simulation.

## Run #8 — verified reconstruction
Source commit 83f1116ffb8473d9733425d2022391c28c900433. Two independent interpreters agree on all 63 cases, including ten new directed cases T01–T08c; 126/126 HDL runs PASS. 20,148 adder vectors and 80,592 ALU vectors checked on both backends (ten extra directed pairs). 34 module checks PASS. See [evidence](../results/evidence/run8/). The counts from the baseline above remain historical; the original separate TV4 package was not available. No width mismatch seen; timescale warnings remain. X/Z checks cover sampled architectural controls and valid writes, not all internal signals.

## Run #14 — selected implementation
126/126 MCU PASS, 63/63 dual oracle, 34 module checks, 20,148 adder and 80,592 ALU vectors, 0 compiler warnings/errors. See [evidence](../results/evidence/run14/) and [demo](demo.md). Direct comparator preserved tested behavior. No exhaustive proof; X/Z checks limited to sampled architectural controls and valid writes.
