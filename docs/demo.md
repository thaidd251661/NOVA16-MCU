# NOVA16 — Verification & Demo
**Đọc trang này trước khi đọc RTL.** Đây là kết quả mô phỏng Verilog thật từ Icarus Verilog trên GitHub Actions, không phải animation tự tạo. Hình dưới là đồ thị mẫu tín hiệu từ log TRACE, không phải ảnh EPWave; VCD gốc tải ở Actions.

## Kết quả chính
| Hạng mục | Kết quả |
|---|---|
| Hai oracle ISA | 63/63 đồng thuận |
| Module cơ sở | 34/34 PASS |
| Adder / ALU vectors | 20.148 / 80.592, mỗi vector kiểm tra cả RCA và CLA |
| Full MCU | 126/126 PASS |
| Compiler | 0 warnings/errors |
| MCU CLA iCE40 | 47,15 MHz (chưa đạt 50 MHz) |
| DE2 | NOT RUN; không yêu cầu chạy kit |

## 1. Smoke: dữ liệu đi qua cả MCU
```asm
ADDI R1,7
ST R1,[R0+0]
LD R2,[R0+0]
ADD R3,R2,R2
OUT R3
HALT
ST R1,[R0+1]
```
![Actual smoke trace](figures/smoke_trace.svg)

Log: C4 forwarding EX/MEM cho ST; C5 stall LD→ADD; C6 PC giữ 04 và EX bubble; C7 hai toán hạng forward MEM/WB; C9 HALT flush, OUT cũ được ghi; C10 GPIO=000E; 11 chu kỳ. Kiểm tra RF R1=7, R2=7, R3=14, DMEM[0]=7, DMEM[1]=0; testbench so sánh toàn bộ RF và DMEM.

## 2. BEQ taken: bỏ lệnh sai đường
![Actual BEQ trace](figures/taken_trace.svg)
8 chu kỳ, taken=1, GPIO=0000. OUT sai đường không được commit.

## 3. SATADD: demo cảm biến
![Actual sensor trace](figures/sensor_demo_trace.svg)
DMEM[0]=30000, DMEM[1]=5000; SATADD trả 32767 (0x7FFF), lưu DMEM[2], xuất GPIO; 11 chu kỳ, 1 stall. Không dùng cảm biến vật lý.

## 4. Bảng kết quả trace (CLA)
| Kịch bản | Chu kỳ | Stall | Taken | GPIO cuối | Kết quả |
|---|---:|---:|---:|---|---|
| [smoke](../results/evidence/run14/traces/smoke.log) | 11 | 1 | 0 | 0x000E | PASS |
| [taken](../results/evidence/run14/traces/taken.log) | 8 | 0 | 1 | 0x0000 | PASS |
| [sensor_demo](../results/evidence/run14/traces/sensor_demo.log) | 11 | 1 | 0 | 0x7FFF | PASS |
| [T01_no_hazard](../results/evidence/run14/traces/T01_no_hazard.log) | 8 | 0 | 0 | 0x0000 | PASS |
| [T02_ex_forward](../results/evidence/run14/traces/T02_ex_forward.log) | 9 | 0 | 0 | 0x000E | PASS |
| [T03_load_use](../results/evidence/run14/traces/T03_load_use.log) | 9 | 1 | 0 | 0x001A | PASS |
| [T04_beq_taken](../results/evidence/run14/traces/T04_beq_taken.log) | 8 | 0 | 1 | 0x0000 | PASS |
| [T05_beq_not_taken](../results/evidence/run14/traces/T05_beq_not_taken.log) | 8 | 0 | 0 | 0x0005 | PASS |
| [T06_halt_drain](../results/evidence/run14/traces/T06_halt_drain.log) | 8 | 0 | 0 | 0x0008 | PASS |

## 5. Xem mô phỏng gốc / chạy lại
- [Actions run #14](https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47298011012) → Jobs → simulation → Run regression. Tải artifact **simulation-evidence**, giải nén, mở `smoke_1.vcd`, `taken_1.vcd`, `sensor_demo_1.vcd`, `alu_boundary.vcd` bằng GTKWave/EPWave (cần công cụ bên ngoài). GitHub không chạy Verilog ngay trên README.
- [CSV 126 ca](../results/evidence/run14/test_summary.csv), [PPA CSV](../results/evidence/run14/ppa.csv), [log trích xuất](../results/evidence/run14/simulation_extract.log).
- Chạy trên máy: `bash scripts/run_tests.sh`. [EDA Playground thủ công](../eda_playground/README.md).
- [Interactive trace viewer HTML](demo_viewer.html): tải file về và mở bằng trình duyệt để xem từng chu kỳ. Viewer phát lại trace đã ghi, không phải simulator RTL live. GitHub file view không chạy JavaScript; không tuyên bố đã deploy Pages.

Nguồn: [commit đã chạy](https://github.com/thaidd251661/NOVA16-MCU/commit/561969a83b82471a5491c60ba6ab9dd423820b6a), [run #14](https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47298011012).
