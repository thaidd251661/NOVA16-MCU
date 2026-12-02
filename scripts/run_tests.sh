#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 scripts/isa_model.py | tee results/model_log.txt
if ! command -v iverilog >/dev/null || ! command -v vvp >/dev/null; then
  echo 'NOT RUN: install Icarus Verilog (iverilog + vvp) to execute HDL.'; exit 2
fi
iverilog -g2001 -Wall -Irtl -s tb_tv1 -o results/tv1_sim rtl/regfile.v rtl/imem.v rtl/dmem.v rtl/gpio.v tb/tb_tv1.v
vvp results/tv1_sim | tee results/tv1_hdl.log
grep -q '^PASS TV1' results/tv1_hdl.log
if grep -q '^FAIL' results/tv1_hdl.log; then exit 1; fi
for f in rtl/alu16.v rtl/pipeline_core.v; do
  if [ ! -f "$f" ]; then echo "NOT RUN full MCU: missing $f"; exit 3; fi
done
for cla in 0 1; do
  iverilog -g2001 -Wall -Irtl -s tb_smoke -Ptb_smoke.USE_CLA=$cla -o results/smoke_sim rtl/*.v tb/tb_smoke.v
  vvp results/smoke_sim | tee "results/smoke_${cla}.log"
  grep -q '^PASS SMOKE' "results/smoke_${cla}.log"
  if grep -q '^FAIL' "results/smoke_${cla}.log"; then exit 1; fi
  cp results/smoke.vcd "results/smoke_${cla}.vcd"
done
