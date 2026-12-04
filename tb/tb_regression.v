// Full-state comparison for both parameter variants. No stub modules.
`timescale 1ns/1ps
`default_nettype none
module tb_regression;
 parameter USE_CLA=0;
 reg clk=0; always #10 clk=~clk;
 reg rst=1;
 wire [15:0] gpio_out;wire halted;
 mcu16 #(.USE_CLA(USE_CLA)) dut(.clk(clk),.rst(rst),.gpio_out(gpio_out),.halted(halted));
 reg [15:0] expected[0:264];
 reg [2047:0] imfile,dmfile,expfile,case_name;
 integer i,cycles=0,errors=0,stalls=0,takens=0,stops=0, fwd_ex=0,fwd_wb=0;
 reg [7:0] oldpc;
 reg [15:0] old_instr;
 reg old_if_valid;
 initial begin
  if(!$value$plusargs("IM=%s",imfile) || !$value$plusargs("DM=%s",dmfile) ||
     !$value$plusargs("EXP=%s",expfile) || !$value$plusargs("CASE=%s",case_name))begin
    $display("FAIL arguments");$finish;
  end
  #1;
  $readmemh(imfile,dut.u_imem.mem);$readmemh(dmfile,dut.u_dmem.mem);$readmemh(expfile,expected);
  if(case_name=="smoke" || case_name=="taken" || case_name=="sensor_demo" ||
     case_name=="T01_no_hazard" || case_name=="T02_ex_forward" || case_name=="T03_load_use" ||
     case_name=="T04_beq_taken" || case_name=="T05_beq_not_taken" || case_name=="T06_halt_drain")begin
     $dumpfile("results/regression_smoke.vcd");$dumpvars(0,tb_regression);
  end
  repeat(2) @(negedge clk);rst=0;
  while(halted!==1'b1 && cycles<1000)begin
    @(posedge clk);
    if((^{dut.u_core.pc,dut.u_core.if_id_valid,dut.u_core.id_ex_valid,dut.u_core.ex_mem_valid,dut.u_core.mem_wb_valid,dut.u_core.stall,dut.u_core.flush,dut.rf_we,dut.mem_we,dut.gpio_we,halted,gpio_out})===1'bx)begin
      errors=errors+1;$display("FAIL unknown control/architectural signal");
    end
    if(dut.rf_we && (^{dut.rf_wa,dut.rf_wd})===1'bx)begin errors=errors+1;$display("FAIL unknown RF write");end
    if(dut.mem_we && (^{dut.mem_addr,dut.mem_wd})===1'bx)begin errors=errors+1;$display("FAIL unknown RAM write");end
    if(dut.gpio_we && (^dut.gpio_wd)===1'bx)begin errors=errors+1;$display("FAIL unknown GPIO write");end
    $display("TRACE cycle=%0d pc=%02h IFID=%b ID=%02h EX=%b EXPC=%02h MEM=%b WB=%b stall=%b flush=%b fwdA=%d fwdB=%d rfwe=%b memwe=%b outwe=%b gpio=%04h",
       cycles+1,dut.u_core.pc,dut.u_core.if_id_valid,dut.u_core.if_id_pc,dut.u_core.id_ex_valid,dut.u_core.id_ex_pc,dut.u_core.ex_mem_valid,dut.u_core.mem_wb_valid,dut.u_core.stall,dut.u_core.flush,dut.u_core.fwd_a_sel,dut.u_core.fwd_b_sel,dut.rf_we,dut.mem_we,dut.gpio_we,gpio_out);
    if(dut.u_core.stall)begin
      stalls=stalls+1;oldpc=dut.u_core.pc;old_instr=dut.u_core.if_id_instr;old_if_valid=dut.u_core.if_id_valid;
      #1;
      if(dut.u_core.pc!==oldpc || dut.u_core.if_id_instr!==old_instr ||
         dut.u_core.if_id_valid!==old_if_valid || dut.u_core.id_ex_valid!==0)begin errors=errors+1;$display("FAIL stall hold/bubble");end
    end else if(dut.u_core.flush)begin
      if(dut.u_core.taken)takens=takens+1;
      if(dut.u_core.stop)stops=stops+1;
      #1;
      if(dut.u_core.if_id_valid!==0||dut.u_core.id_ex_valid!==0)begin errors=errors+1;$display("FAIL flush");end
    end
    if(dut.u_core.id_ex_valid && (dut.u_core.fwd_a_sel==1||dut.u_core.fwd_b_sel==1))fwd_ex=fwd_ex+1;
    if(dut.u_core.id_ex_valid && (dut.u_core.fwd_a_sel==2||dut.u_core.fwd_b_sel==2))fwd_wb=fwd_wb+1;
    @(negedge clk);cycles=cycles+1;
  end
  if(halted!==1||stops!=1)begin errors=errors+1;$display("FAIL halt timeout/count");end
  repeat(3)begin
    @(posedge clk);
    if(dut.rf_we!==0||dut.mem_we!==0||dut.gpio_we!==0)begin errors=errors+1;$display("FAIL posthalt commit");end
  end
  @(negedge clk);
  for(i=0;i<8;i=i+1)if(dut.u_rf.regs[i]!==expected[i])begin errors=errors+1;$display("FAIL RF[%0d] expected=%h got=%h",i,expected[i],dut.u_rf.regs[i]);end
  for(i=0;i<256;i=i+1)if(dut.u_dmem.mem[i]!==expected[i+8])begin errors=errors+1;$display("FAIL DMEM[%0d] expected=%h got=%h",i,expected[i+8],dut.u_dmem.mem[i]);end
  if(gpio_out!==expected[264])begin errors=errors+1;$display("FAIL GPIO");end
  if(case_name=="smoke" && (stalls!=1 || takens!=0))begin errors=errors+1;$display("FAIL smoke stall/branch count");end
  if((case_name=="no_false_stall" || case_name=="load_r0") && stalls!=0)begin errors=errors+1;$display("FAIL false stall");end
  if(case_name=="taken" && takens!=1)begin errors=errors+1;$display("FAIL taken count");end
  if(case_name=="not_taken" && takens!=0)begin errors=errors+1;$display("FAIL not_taken count");end
  if(case_name=="load_store_out" && stalls!=2)begin errors=errors+1;$display("FAIL LD to ST/OUT stalls");end
  if(case_name=="load_branch" && stalls!=1)begin errors=errors+1;$display("FAIL LD to BEQ stalls");end
  if(case_name=="T01_no_hazard" && stalls!=0)begin errors=errors+1;$display("FAIL no hazard");end
  if(case_name=="T03_load_use" && stalls!=1)begin errors=errors+1;$display("FAIL load use");end
  if(case_name=="T04_beq_taken" && takens!=1)begin errors=errors+1;$display("FAIL branch taken");end
  if(case_name=="T05_beq_not_taken" && takens!=0)begin errors=errors+1;$display("FAIL branch not taken");end
  if(errors==0)$display("PASS MCU case=%0s cla=%0d cycles=%0d stall=%0d taken=%0d gpio=%h",case_name,USE_CLA,cycles,stalls,takens,gpio_out);
  else $display("FAIL MCU case=%0s cla=%0d errors=%0d",case_name,USE_CLA,errors);
  $finish;
 end
endmodule
`default_nettype wire
