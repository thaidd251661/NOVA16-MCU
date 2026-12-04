`timescale 1ns/1ps
// TV3: in-order five-stage pipeline, async IMEM/DMEM.
`default_nettype none
module pipeline_core(
 input wire clk,rst,
 output wire [7:0] instr_addr,input wire [15:0] instr,
 output wire [2:0] rf_ra1,rf_ra2,input wire [15:0] rf_rd1,rf_rd2,
 output wire rf_we,output wire [2:0] rf_wa,output wire [15:0] rf_wd,
 output wire [15:0] alu_a,alu_b,output wire [2:0] alu_op,
 input wire [15:0] alu_y,input wire alu_z,alu_n,alu_c,alu_v,
 output wire [7:0] mem_addr,output wire mem_we,output wire [15:0] mem_wd,input wire [15:0] mem_rd,
 output wire gpio_we,output wire [15:0] gpio_wd,output reg halted);
 reg [7:0] pc,if_id_pc,id_ex_pc;
 reg if_id_valid,id_ex_valid,ex_mem_valid,mem_wb_valid,halt_pending;
 reg [15:0] if_id_instr;
 wire legal,d_use1,d_use2,d_imm_sel,d_rw,d_load,d_store,d_branch,d_out,d_halt;
 wire [2:0] d_rs1,d_rs2,d_rd,d_op;
 wire [15:0] d_imm;
 decoder u_dec(.instr(if_id_instr),.legal(legal),.rs1(d_rs1),.rs2(d_rs2),.rd(d_rd),
 .use1(d_use1),.use2(d_use2),.imm(d_imm),.op(d_op),.imm_sel(d_imm_sel),
 .regwrite(d_rw),.memread(d_load),.memwrite(d_store),.branch(d_branch),.out(d_out),.halt(d_halt));
 reg [2:0] x_rs1,x_rs2,x_rd,x_op,m_rd,w_rd;
 reg [15:0] x_a,x_b,x_imm,m_y,m_data,w_value;
 reg x_use1,x_use2,x_imm_sel,x_rw,x_load,x_store,x_branch,x_out,x_halt;
 reg m_rw,m_load,m_store,m_out,w_rw;
 wire [1:0] fwd_a_sel,fwd_b_sel;
 wire raw_stall;
 forwarding u_fwd(.use1(x_use1),.use2(x_use2),.rs1(x_rs1),.rs2(x_rs2),
 .m_valid(ex_mem_valid),.m_write(m_rw),.m_load(m_load),.m_rd(m_rd),
 .w_valid(mem_wb_valid),.w_write(w_rw),.w_rd(w_rd),.sel1(fwd_a_sel),.sel2(fwd_b_sel));
 hazard u_hazard(.id_valid(if_id_valid&&legal),.id_use1(d_use1),.id_use2(d_use2),
 .id_rs1(d_rs1),.id_rs2(d_rs2),.ex_valid(id_ex_valid),.ex_load(x_load),.ex_rd(x_rd),.stall(raw_stall));
 wire [15:0] fa=(fwd_a_sel==1)?m_y:(fwd_a_sel==2)?w_value:x_a;
 wire [15:0] fb=(fwd_b_sel==1)?m_y:(fwd_b_sel==2)?w_value:x_b;
 // Experiment: compare forwarded operands in parallel with ALU.
 wire taken=id_ex_valid && x_branch && (fa==fb);
 wire stop=id_ex_valid && x_halt;
 wire flush=!rst && (taken||stop);
 wire stall=!rst && !flush && !halt_pending && !halted && raw_stall;
 assign instr_addr=pc;
 assign rf_ra1=d_rs1;assign rf_ra2=d_rs2;
 assign alu_a=fa;assign alu_b=x_imm_sel?x_imm:fb;assign alu_op=x_op;
 assign rf_we=!rst && mem_wb_valid && w_rw && w_rd!=0;
 assign rf_wa=w_rd;assign rf_wd=w_value;
 assign mem_addr=m_y[7:0];assign mem_wd=m_data;
 assign mem_we=!rst && ex_mem_valid && m_store;
 assign gpio_we=!rst && ex_mem_valid && m_out;assign gpio_wd=m_data;
 always @(posedge clk) begin
   if(rst)begin
     pc<=0;if_id_pc<=0;id_ex_pc<=0;if_id_instr<=0;
     if_id_valid<=0;id_ex_valid<=0;ex_mem_valid<=0;mem_wb_valid<=0;
     halt_pending<=0;halted<=0;
     x_rs1<=0;x_rs2<=0;x_rd<=0;x_op<=0;x_a<=0;x_b<=0;x_imm<=0;
     x_use1<=0;x_use2<=0;x_imm_sel<=0;x_rw<=0;x_load<=0;x_store<=0;x_branch<=0;x_out<=0;x_halt<=0;
     m_rd<=0;m_y<=0;m_data<=0;m_rw<=0;m_load<=0;m_store<=0;m_out<=0;
     w_rd<=0;w_value<=0;w_rw<=0;
   end else begin
     // Old instructions always advance/commit, even during redirect or stall.
     mem_wb_valid<=ex_mem_valid;w_rd<=m_rd;w_rw<=m_rw;w_value<=m_load?mem_rd:m_y;
     ex_mem_valid<=id_ex_valid && !x_halt;m_rd<=x_rd;m_y<=alu_y;
     m_data<=x_out?fa:fb;m_rw<=x_rw;m_load<=x_load;m_store<=x_store;m_out<=x_out;
     if(taken)begin
       pc<=id_ex_pc+8'd1+x_imm[7:0];if_id_valid<=0;id_ex_valid<=0;
     end else if(stop)begin
       halt_pending<=1;if_id_valid<=0;id_ex_valid<=0;
     end else if(halt_pending||halted)begin
       if_id_valid<=0;id_ex_valid<=0;
       if(!ex_mem_valid && !mem_wb_valid)halted<=1;
     end else if(stall)begin
       id_ex_valid<=0; // hold PC and IF/ID; bubble in EX
     end else begin
       if_id_valid<=1;if_id_pc<=pc;if_id_instr<=instr;pc<=pc+8'd1;
       id_ex_valid<=if_id_valid && legal;id_ex_pc<=if_id_pc;
       x_rs1<=d_rs1;x_rs2<=d_rs2;x_rd<=d_rd;x_op<=d_op;
       x_a<=rf_rd1;x_b<=rf_rd2;x_imm<=d_imm;
       x_use1<=d_use1;x_use2<=d_use2;x_imm_sel<=d_imm_sel;
       x_rw<=d_rw;x_load<=d_load;x_store<=d_store;x_branch<=d_branch;x_out<=d_out;x_halt<=d_halt;
     end
   end
 end
endmodule
`default_nettype wire
