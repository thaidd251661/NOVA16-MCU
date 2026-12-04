# TV5 — Area/delay and FPGA feasibility

## Optional board target: Altera DE2 (NOT RUN)
Assume original DE2 (Cyclone II EP2C35F672C6), not DE2-70/DE2-115. Check marking/device selection on actual board before compilation. Use Quartus II with Cyclone II support (e.g. 13.0 SP1), TimeQuest, clock target 50 MHz / 20 ns. Compare RCA/CLA and SATADD enabled/disabled with identical part, constraints, registered benchmark boundaries and fitter settings. Record total logic elements, registers, memory bits, Fmax, worst setup slack and timing paths; never substitute iCE40 LUT counts for DE2 LEs. Full MCU should also be compiled separately. Physical demo plan: clock CLOCK_50, reset from KEY[0] with synchronization, GPIO result displayed on LEDR[15:0], halted indicator on LEDR[16]. Pin assignments must match the exact board manual; do not program before confirming device and pinout. No DE2 compilation or board test has been performed yet.

Board reference: https://www.terasic.com.tw/cgi-bin/page/archive.pl?CategoryNo=165&Language=English&No=30&PartNo=2

## Measured iCE40 reference
Target HX8K-CT256, Yosys synth_ice40 and nextpnr-ice40, same registered boundary, same seed 1 and 50 MHz target. Clock period 20 ns. Run scripts/run_ppa.sh. Tool version, netlists, placement logs and report JSON are saved in results/ppa; parse_ppa.py reads actual LUT4, carry, FF and routed Fmax. Use same tool build and device for comparison. Benchmark does not include external board pin constraints. No physical test, hold signoff or ASIC mm² result.
 
Compare RCA/CLA adder wrappers first; compare ALU RCA/CLA with SATADD and RCA with/without SATADD; finally compare full MCU initialized to sensor_demo (program-specific optimization caveat). MCU asynchronous data memory may map to distributed logic; synchronous BRAM requires redesign/retiming. I/O timing, board constraints and placement/route need checking before claiming a usable board design. A benchmark meeting 50 MHz alone does not establish MCU 50 MHz.
 
Delta area% = (LUT_CLA-LUT_RCA)/LUT_RCA×100; if actual single-clock Fmax is known, equivalent period =1000/Fmax MHz ns; relative delay improvement from periods = (period_RCA-period_CLA)/period_RCA×100. Report both if available; do not equate internal clock period to standalone gate propagation. FPGA carry chains can favor RCA or make netlists similar. CLA adds fan-in and wiring; compare actual mapping rather than assume. Tool results NOT RUN in local environment (no installed tools); CI may produce actual reports. results/ppa_status.csv is intentionally NOT RUN until measured.

## Measured reference — run #8
See [CSV](../results/evidence/run8/ppa.csv) and [raw artifacts](https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47296491050), exact RTL commit `83f1116ffb8473d9733425d2022391c28c900433`. RCA/CLA MCU: 485/495 LUT4, 35.950531/36.632721 MHz, both FAIL 50 MHz. CLA Fmax +1.90%, LUT4 +2.06%. DE2 remains NOT RUN. Explicit Full Adder hierarchy changed the mapping; old run #7 data is historical. Historical run #8; superseded by run #14 below.

## BEQ fast comparator: selected implementation
Run #12 baseline (SUB/Z): RCA 35.950531 MHz / 485 LUT4; CLA 36.632721 MHz / 495 LUT4. Run #14 direct equality: RCA 42.378269 MHz / 496 LUT4; CLA 47.147575 MHz / 513 LUT4. Improvements +17.88% and +28.70% Fmax respectively, with +2.27% and +3.64% LUT4. Both full MCU variants remain below 50 MHz. See [baseline CSV](../results/evidence/run12/ppa.csv) and [selected CSV](../results/evidence/run14/ppa.csv). Same tool/device/seed; no physical board run. The CLA variant is selected as preferred performance configuration; default USE_CLA remains 0 to preserve v1.0. MCU PPA is program-initialized sensor_demo, not general board signoff.
