# Interface contract v1.0 — TV1
Hợp đồng v1.0 giữ nguyên port, width và opcode. Verilog-2001, named ports, clock cạnh lên, rst đồng bộ active-high. Không tự đổi tên/width/opcode.

| Module | Input | Output | Owner |
|---|---|---|---|
| regfile | clk,rst,we; ra1,ra2,wa[2:0]; wd[15:0] | rd1,rd2[15:0] | TV1 |
| imem (INIT_FILE) | addr[7:0] | instr[15:0] | TV1 |
| dmem (INIT_FILE) | clk,we,addr[7:0],wd[15:0] | rd[15:0] | TV1 |
| gpio | clk,rst,we,wd[15:0] | gpio_out[15:0] | TV1 |
| alu16 (USE_CLA, ENABLE_SAT) | a,b[15:0],op[2:0] | y[15:0],z,n,c,v | TV2 |
| rca16 / cla16 | a,b[15:0],cin | sum[15:0],cout | TV2 |
| mcu16 (USE_CLA, IMEM_FILE, DMEM_FILE) | clk,rst | gpio_out[15:0],halted | TV1 |

## pipeline_core (TV3)
```verilog
module pipeline_core(
    input wire clk, rst,
    output wire [7:0] instr_addr, input wire [15:0] instr,
    output wire [2:0] rf_ra1, rf_ra2,
    input wire [15:0] rf_rd1, rf_rd2,
    output wire rf_we, output wire [2:0] rf_wa,
    output wire [15:0] rf_wd,
    output wire [15:0] alu_a, alu_b, output wire [2:0] alu_op,
    input wire [15:0] alu_y, input wire alu_z, alu_n, alu_c, alu_v,
    output wire [7:0] mem_addr, output wire mem_we,
    output wire [15:0] mem_wd, input wire [15:0] mem_rd,
    output wire gpio_we, output wire [15:0] gpio_wd,
    output wire halted
);
```
- instr_addr là PC IF; instr async. RF địa chỉ ID, read async và WB→ID bypass. RF write MEM/WB valid & regwrite & rd!=0.
- ALU inputs EX sau forwarding; ADD cho ADDI/LD/ST, SUB vẫn được decoder chọn cho BEQ; redirect dùng comparator trực tiếp fa==fb (run #14).
- mem_addr=EX/MEM alu_y[7:0]; mem_wd dữ liệu store forwarded; valid ST mới write. gpio_we valid OUT tại MEM. halted sticky sau drain.
- IF/ID: valid,pc,instr. ID/EX: valid,pc,src1/src2,uses1/2,rd,val1/2,imm16,off6,alu_op,alu_src_imm,regwrite,memread,memwrite,wb_mem,branch,out,halt. EX/MEM: valid,rd,alu_y,store/out_data,regwrite,memread,memwrite,wb_mem,out. MEM/WB: valid,rd,alu_y,load_data,regwrite,wb_mem.
- RF source mapping: R rs/rt; ADDI r/0; LD base/0; ST base/rt; BEQ rs/rt; OUT r/0; HALT/illegal 0/0.
- Forward từng nguồn EX (cả ST data/OUT/BEQ). EX/MEM ALU ưu tiên MEM/WB. Không forward địa chỉ LD như data; nếu ID/EX LD valid rd!=0 trùng nguồn thật ở ID, giữ PC/IF-ID, bubble ID/EX 1 chu kỳ, tầng cũ tiến; rồi forward MEM/WB. Stall cả LD→ST data, LD→OUT, LD→BEQ.
- BEQ resolve EX predict not taken; taken redirect, hủy IF/ID và ID/EX trẻ, không delay slot. HALT resolve EX, hủy trẻ và giữ fetch, drain rồi halted; không halt tại ID.
- Priority reset > EX redirect/HALT > halt_pending/halted > load-use > normal. Side effect chỉ khi valid. Top chặn write khi reset; RAM không reset hàng loạt.
- IMEM/DMEM async read; LD address EX/MEM → DMEM → MEM/WB. Không đổi sang synchronous BRAM nếu chưa cập nhật pipeline.
- TV4 trace pc, if_id_valid, id_ex_valid, ex_mem_valid, mem_wb_valid, stall, flush, fwd_a_sel, fwd_b_sel và WB/DMEM/GPIO writes. Tên nội bộ đề xuất; nếu khác báo TV4. Top instances: u_core,u_rf,u_imem,u_dmem,u_alu,u_gpio; arrays u_rf.regs,u_dmem.mem.

TV2 xác nhận ALU ports/op/flags; TV3 core/reset/hazard; TV4 hierarchy/hex/expected; TV5 part/tool/init/timing. Mọi thay đổi cần revision, lý do, owner, reviewer và cập nhật ISA/test/report đồng thời.
