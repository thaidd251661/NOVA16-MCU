<div align="center">

<img src="docs/assets/nova16-banner.svg" alt="NOVA16 — 16-bit pipelined microcontroller" width="100%">

**A compact 16-bit Harvard microcontroller · ALU Innovation · Group 02**

[![Verification](https://github.com/thaidd251661/NOVA16-MCU/actions/workflows/verify.yml/badge.svg?branch=develop)](https://github.com/thaidd251661/NOVA16-MCU/actions/workflows/verify.yml?query=branch%3Adevelop)
![Verilog](https://img.shields.io/badge/RTL-Verilog--2001-315e86?style=flat-square)
![FPGA](https://img.shields.io/badge/FPGA-Altera%20DE2-1d8279?style=flat-square)
![Clock target](https://img.shields.io/badge/Clock%20target-50%20MHz-5369a3?style=flat-square)

[Kiến trúc](#01--kiến-trúc) · [ALU Innovation](#02--alu-innovation) · [Kiểm thử](#03--kiểm-thử) · [Bắt-đầu](#04--bắt-đầu) · [Tài liệu](#05--tài-liệu)

</div>

---

NOVA16 là đồ án thiết kế vi điều khiển 16-bit phục vụ học tập về thiết kế số. Trọng tâm là so sánh hai cấu trúc bộ cộng, tái sử dụng phần cứng cộng/trừ và bổ sung phép cộng bão hòa có dấu (SATADD), tích hợp trong một CPU pipeline 5 tầng.

> [!NOTE]
> **Functional verification PASS — 126/126 MCU runs, 0 compiler warnings/errors.** Tested [561969a](https://github.com/thaidd251661/NOVA16-MCU/commit/561969a83b82471a5491c60ba6ab9dd423820b6a) · [Actions #14](https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47298011012). MCU CLA đạt 47,15 MHz trên iCE40; chưa đạt 50 MHz. DE2 NOT RUN, không yêu cầu chạy kit.

## Xem kết quả ngay

**[🔬 Verification & Demo — waveform, trace và kết quả](docs/demo.md)** · [126 test cases CSV](results/evidence/run14/test_summary.csv) · [PPA CSV](results/evidence/run14/ppa.csv) · [Actions gốc](https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47298011012)

![Smoke trace from actual simulation](docs/figures/smoke_trace.svg)

GPIO = 0x000E; 11 chu kỳ, 1 stall; HALT loại bỏ lệnh ST sai đường. Xem hướng dẫn tải VCD hoặc mở trace viewer ở trang Demo.

## 01 — Kiến trúc

| Thành phần | Đặc tả |
| :--- | :--- |
| Data / instruction width | 16 bit |
| ISA | 12 lệnh, mã lệnh 16 bit |
| Program counter | 8 bit, địa chỉ theo word |
| Register file | 8 × 16 bit, R0 = 0 |
| Instruction / data memory | Hai không gian riêng, mỗi bộ nhớ 256 × 16 bit |
| Pipeline | IF → ID → EX → MEM → WB |
| Hazard handling | Forwarding, load-use stall, branch flush, HALT drain |
| GPIO | Output 16 bit |
| FPGA mục tiêu | Altera DE2, Cyclone II; xác nhận mã chip trước khi compile |
| Clock mục tiêu | 50 MHz / 20 ns — chưa phải kết quả đo trên DE2 |

```mermaid
flowchart LR
    IF["IF · Fetch"] --> ID["ID · Decode / RF"]
    ID --> EX["EX · ALU / Branch"]
    EX --> MEM["MEM · Data / GPIO"]
    MEM --> WB["WB · Writeback"]
    WB -. Writeback .-> ID
    MEM -. Forwarding .-> EX
    WB -. Forwarding .-> EX
    EX -. Redirect .-> IF
    classDef stage fill:#15364a,stroke:#6ad9c7,color:#effcff,stroke-width:1.5px;
    classDef alu fill:#1e4960,stroke:#83b0ff,color:#effcff,stroke-width:2px;
    class IF,ID,MEM,WB stage;
    class EX alu;
```

Sơ đồ khái quát; [datapath chi tiết](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/datapath.md) mô tả thêm các khối và đường điều khiển.

## 02 — ALU Innovation

| Kiến trúc | Đặc điểm |
| :--- | :--- |
| **RCA** — Ripple Carry Adder | Chuỗi carry nối tiếp 16 bit, cấu trúc đơn giản |
| **CLA** — Carry Lookahead Adder | Lookahead hai cấp, 4 nhóm × 4 bit |
| **Shared add/sub** | Dùng chung một bộ cộng với B XOR SUB và Cin = SUB |
| **SATADD** | Giới hạn kết quả có dấu trong khoảng −32768 đến +32767 |

`ADD` · `SUB` · `AND` · `OR` · `XOR` · `SATADD` · `ADDI` · `LD` · `ST` · `BEQ` · `OUT` · `HALT`

Ví dụ ứng dụng SATADD: cộng hai giá trị cảm biến 30.000 và 5.000. ADD 16-bit cho 0x88B8 (−30.536 nếu diễn giải có dấu), còn SATADD trả 0x7FFF (32.767). Đây là ví dụ dữ liệu khởi tạo bộ nhớ, không phải phép đo cảm biến vật lý.

Xem [thiết kế ALU](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/alu_design.md) để biết công thức carry, overflow và bảng vector.

## 03 — Kiểm thử

| Phạm vi | Quy mô bộ kiểm thử |
| :--- | ---: |
| Direct adder vectors | 20.148 |
| ALU operation vectors | 80.592 |
| MCU programs | 63 |
| MCU runs (RCA + CLA) | 126 |

Run #14: 126/126 PASS, 34/34 module checks, hai oracle đồng thuận 63 chương trình; 0 compiler warnings/errors. [Log và CSV](results/evidence/run14/) · [Artifacts gốc](https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47298011012). X/Z được kiểm ở điều khiển và dữ liệu ghi hợp lệ.

**FPGA:** iCE40 là nền tảng PPA thực nghiệm. DE2 là mục tiêu triển khai tùy chọn, NOT RUN. Không thay thế số liệu DE2 bằng số liệu iCE40.

## 04 — Bắt đầu

Dùng commit đã kiểm chứng hoặc nhánh tích hợp; mở Demo trước nếu chỉ cần xem kết quả. Cần Python 3.10+, Bash và Icarus Verilog (`iverilog`, `vvp`).

```bash
git clone -b develop https://github.com/thaidd251661/NOVA16-MCU.git
cd NOVA16-MCU
bash scripts/run_tests.sh
```

Chạy riêng mô hình ISA: `python3 scripts/isa_model.py`. Script regression sinh các file HEX, so sánh trạng thái kiến trúc và lưu log/VCD trong `results/`.

Benchmark iCE40 (cần Yosys + nextpnr-ice40): `bash scripts/run_ppa.sh`.

| Cấu hình (run #14) | LUT4 | Fmax MHz | 50 MHz |
|---|---:|---:|---|
| RCA adder | 37 | 79.19 | PASS |
| CLA adder | 41 | 73.94 | PASS |
| ALU RCA no SAT | 113 | 71.79 | PASS |
| ALU RCA + SAT | 128 | 54.86 | PASS |
| ALU CLA + SAT | 128 | 54.92 | PASS |
| MCU RCA | 496 | 42.38 | FAIL |
| MCU CLA | 513 | 47.15 | FAIL |

DE2 scaffold: `python3 scripts/gen_regression.py`, then `quartus_sh -t fpga/run_quartus_ppa.tcl` from repo root after confirming exact part. NOT RUN; no pin assignments. [EDA Playground guide](eda_playground/README.md).

```text
NOVA16-MCU/
├── rtl/        # MCU, ALU, pipeline, memory & GPIO
├── tb/         # Module / ALU / full-state regression
├── scripts/    # ISA model, test generation, simulation, PPA
├── fpga/       # Registered benchmarks & clock constraints
├── docs/       # Architecture, contracts and technical notes
├── tests/      # Generated test programs
├── results/    # Evidence and measurement status
└── .github/    # Verification workflow
```

## 05 — Tài liệu

| Tài liệu | Nội dung |
| :--- | :--- |
| [ISA](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/isa.md) | Encoding và ngữ nghĩa 12 lệnh |
| [Interface](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/interface.md) | Chuẩn giao tiếp RTL |
| [ALU Design](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/alu_design.md) | RCA, CLA, SATADD, flags |
| [Pipeline](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/pipeline.md) | Control, forwarding, stall, flush |
| [Verification](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/verification.md) | Test plan và regression |
| [FPGA & PPA](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/ppa.md) | DE2 và phương pháp so sánh diện tích / tốc độ |
| [Team workflow](https://github.com/thaidd251661/NOVA16-MCU/blob/develop/docs/team.md) | Phân công 5 vai trò |

---

<div align="center">

**NOVA16 · Group 02 / ALU Innovation**

Designed for learning. Built in Verilog. Verified with reproducible tests.

</div>
