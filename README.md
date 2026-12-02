# NOVA16 / TV1 — Architecture handoff v1.0
Đọc [ISA](docs/isa.md) và [interface](docs/interface.md) trước khi viết thêm RTL. Đây là baseline TV1, chưa có xác nhận TV2–TV5.

- rtl/: RF, IMEM, DMEM, GPIO, mcu16 wiring và ISA constants.
- scripts/isa_model.py: assembler + oracle ISA tuần tự, sinh 12 chương trình và expected.
- tb/: test module TV1 và smoke MCU.
- results/: kết quả Python; chưa xác nhận HDL/PPA.

## Chạy
```sh
python3 scripts/isa_model.py
bash scripts/run_tests.sh
```
Cần Icarus Verilog (iverilog, vvp). TV2 cung cấp alu16/rca16/cla16; TV3 cung cấp pipeline_core và module con. Chỉ compile toàn MCU sau khi đủ module. Không dùng stub làm sản phẩm cuối.
Smoke expected: R1=7,R2=7,R3=14,R0=0; DMEM[0]=7, DMEM[1]=0; GPIO=000E, halted=1. Baseline LD→ADD stall 1 chu kỳ; Python không kiểm chứng stall.
50 MHz là mục tiêu, không phải kết quả. Async read memory có thể không map BRAM. Chưa đo FPGA.
