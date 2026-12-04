#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p results results/tv3
rm -f results/regression_smoke.vcd
python3 scripts/isa_model.py | tee results/model_log.txt
python3 scripts/gen_regression.py
if ! command -v iverilog >/dev/null || ! command -v vvp >/dev/null; then echo 'NOT RUN HDL: missing Icarus Verilog'; exit 2; fi
iverilog -V > results/iverilog_version.txt 2>&1
check(){ vvp "$1" "${@:3}" | tee "$2"; grep -q '^PASS ' "$2"; if grep -q '^FAIL' "$2"; then exit 1; fi; }
iverilog -g2001 -Wall -Irtl -s tb_tv1 -o results/tv1_sim rtl/*.v tb/tb_tv1.v
check results/tv1_sim results/tv1_hdl.log
iverilog -g2001 -Wall -Irtl -s tb_alu -o results/alu_sim rtl/*.v tb/tb_alu.v
check results/alu_sim results/alu_hdl.log
: > results/regression.log
for cla in 0 1; do
  iverilog -g2001 -Wall -Irtl -s tb_regression -Ptb_regression.USE_CLA=$cla -o results/regression_sim rtl/*.v tb/tb_regression.v
  while IFS= read -r name; do
    p="tests/generated/$name"
    rm -f results/regression_smoke.vcd
    check results/regression_sim results/case_hdl.log "+IM=${p}_im.hex" "+DM=${p}_dm.hex" "+EXP=${p}_expected.hex" "+CASE=$name"
    grep '^PASS MCU' results/case_hdl.log >> results/regression.log
    if [ -f results/regression_smoke.vcd ];then
      cp results/regression_smoke.vcd "results/${name}_${cla}.vcd"
      cp results/case_hdl.log "results/tv3/${name}_${cla}.log"
    fi
  done < tests/generated/manifest.txt
done
expected=$((2 * $(wc -l < tests/generated/manifest.txt)))
actual=$(wc -l < results/regression.log)
test "$actual" -eq "$expected"
echo "PASS all MCU runs: $actual"
python3 scripts/summarize_tests.py
