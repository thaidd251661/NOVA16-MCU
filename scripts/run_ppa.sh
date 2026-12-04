#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p results/ppa
for cmd in yosys nextpnr-ice40; do command -v "$cmd" >/dev/null || { echo "NOT RUN PPA: missing $cmd"; exit 2; };done
yosys -V > results/ppa/yosys_version.txt
nextpnr-ice40 --version > results/ppa/nextpnr_version.txt 2>&1
python3 scripts/isa_model.py > /dev/null
python3 scripts/gen_regression.py > /dev/null
# Same HX8K/CT256, 50 MHz, seed=1, unconstrained package pins.
# No bitstream/hardware claim; comparison of routed internal clock paths.
run(){
 local name="$1" top="$2" params="$3"
 yosys -Q -T -l "results/ppa/$name.yosys.log" -p "read_verilog -Irtl rtl/*.v fpga/benchmark_top.v; $params; synth_ice40 -top $top -json results/ppa/$name.json; stat" > "results/ppa/$name.console.log"
 nextpnr-ice40 --hx8k --package ct256 --json "results/ppa/$name.json" --asc "results/ppa/$name.asc" --freq 50 --seed 1 --pcf-allow-unconstrained --timing-allow-fail --report "results/ppa/$name.report.json" > "results/ppa/$name.route.log" 2>&1
}
run rca benchmark_top 'chparam -set USE_CLA 0 benchmark_top'
run cla benchmark_top 'chparam -set USE_CLA 1 benchmark_top'
run alu_rca alu_benchmark_top 'chparam -set USE_CLA 0 -set ENABLE_SAT 1 alu_benchmark_top'
run alu_cla alu_benchmark_top 'chparam -set USE_CLA 1 -set ENABLE_SAT 1 alu_benchmark_top'
run alu_rca_no_sat alu_benchmark_top 'chparam -set USE_CLA 0 -set ENABLE_SAT 0 alu_benchmark_top'
run mcu_rca mcu16 'chparam -set USE_CLA 0 -set IMEM_FILE "tests/generated/sensor_demo_im.hex" -set DMEM_FILE "tests/generated/sensor_demo_dm.hex" mcu16'
run mcu_cla mcu16 'chparam -set USE_CLA 1 -set IMEM_FILE "tests/generated/sensor_demo_im.hex" -set DMEM_FILE "tests/generated/sensor_demo_dm.hex" mcu16'
python3 scripts/parse_ppa.py
