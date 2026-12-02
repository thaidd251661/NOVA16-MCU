# Datapath — sơ đồ logic
```mermaid
flowchart LR
  PC --> IMEM
  IMEM --> IFID
  IFID --> ID
  RF --> ID
  ID --> IDEX
  IDEX --> FWD
  FWD --> ALU
  ALU --> EXMEM
  EXMEM --> DMEM
  DMEM --> MEMWB
  EXMEM --> MEMWB
  EXMEM --> GPIO
  MEMWB --> RF
  MEMWB --> FWD
  EXMEM --> FWD
  ALU --> BRANCH[Branch / HALT control]
  BRANCH --> PC
  BRANCH --> IFID
  ID --> HAZARD[Load-use hazard]
  HAZARD --> IFID
  HAZARD --> IDEX
```
Sơ đồ logic, không phải netlist đã tổng hợp. RF 8×16, memory mỗi khối 256×16, GPIO 16-bit, PC 8-bit. Memory đọc tổ hợp; mục tiêu 20ns chưa đo.
