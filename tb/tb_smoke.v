`timescale 1ns/1ps
`default_nettype none
module tb_smoke;
 parameter USE_CLA=0;
 reg clk=0; always #10 clk=~clk;
 reg rst=1;
 wire [15:0] gpio_out; wire halted;
 integer cycles=0;
 mcu16 #(.USE_CLA(USE_CLA),.IMEM_FILE("tests/smoke.hex"),.DMEM_FILE("tests/smoke_data.hex")) dut(.clk(clk),.rst(rst),.gpio_out(gpio_out),.halted(halted));
 initial begin
   $dumpfile("results/smoke.vcd");$dumpvars(0,tb_smoke);
   repeat(2) @(negedge clk); rst=0;
   while(halted!==1'b1 && cycles<100) begin @(negedge clk); cycles=cycles+1;end
   repeat(3) @(negedge clk);
   if(halted===1'b1 && gpio_out===16'd14 && dut.u_rf.regs[1]===16'd7 && dut.u_rf.regs[2]===16'd7 && dut.u_rf.regs[3]===16'd14 && dut.u_rf.regs[0]===16'd0 && dut.u_dmem.mem[0]===16'd7 && dut.u_dmem.mem[1]===16'd0)
      $display("PASS SMOKE USE_CLA=%0d cycles=%0d",USE_CLA,cycles);
   else $display("FAIL SMOKE USE_CLA=%0d cycles=%0d gpio=%h halted=%b",USE_CLA,cycles,gpio_out,halted);
   $finish;
 end
endmodule
`default_nettype wire
