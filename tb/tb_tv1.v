`timescale 1ns/1ps
`default_nettype none
module tb_tv1;
 reg clk=0; always #10 clk=~clk;
 reg rst=1,rf_we=0,dm_we=0,g_we=0;
 reg [2:0] ra1=0,ra2=0,wa=0;
 reg [7:0] ia=0,da=0;
 reg [15:0] wd=0,dm_wd=0,g_wd=0;
 wire [15:0] rd1,rd2,ins,dm_rd,gout;
 integer errors=0,checks=0,i;
 regfile rf(.clk(clk),.rst(rst),.we(rf_we),.ra1(ra1),.ra2(ra2),.wa(wa),.wd(wd),.rd1(rd1),.rd2(rd2));
 imem #(.INIT_FILE("tests/smoke.hex")) rom(.addr(ia),.instr(ins));
 dmem ram(.clk(clk),.we(dm_we),.addr(da),.wd(dm_wd),.rd(dm_rd));
 gpio g(.clk(clk),.rst(rst),.we(g_we),.wd(g_wd),.gpio_out(gout));
 task check;
 input [15:0] actual,expected; input [255:0] label;
 begin checks=checks+1; if(actual!==expected) begin errors=errors+1; $display("FAIL %s exp=%h actual=%h",label,expected,actual);end end
 endtask
 initial begin
  $dumpfile("results/tv1.vcd");$dumpvars(0,tb_tv1);
  @(posedge clk);#1;check(gout,0,"GPIO reset");
  for(i=0;i<8;i=i+1)begin ra1=i;ra2=i;#1;check(rd1,0,"RF reset rd1");check(rd2,0,"RF reset rd2");end
  @(negedge clk);rst=0;rf_we=1;wa=3;ra1=3;ra2=3;wd=16'hA55A;#1;check(rd1,16'hA55A,"bypass1");check(rd2,16'hA55A,"bypass2");
  @(posedge clk);#1;rf_we=0;#1;check(rd1,16'hA55A,"RF write");
  @(negedge clk);rf_we=1;wa=0;ra1=0;wd=16'hFFFF;#1;check(rd1,0,"R0 bypass suppressed");
  @(posedge clk);#1;rf_we=0;#1;check(rd1,0,"R0 immutable");
  @(negedge clk);ia=0;da=0;dm_we=1;dm_wd=16'h1234;g_we=1;g_wd=16'hBEEF;#1;check(ins,16'h1207,"ROM addr0");check(dm_rd,0,"RAM initial");check(gout,0,"GPIO before edge");
  @(posedge clk);#1;check(dm_rd,16'h1234,"RAM addr0 write");check(gout,16'hBEEF,"GPIO write");
  @(negedge clk);ia=255;da=255;dm_wd=16'h5678;g_we=0;#1;check(ins,16'hF000,"ROM addr255");
  @(posedge clk);#1;check(dm_rd,16'h5678,"RAM addr255 write");check(gout,16'hBEEF,"GPIO hold");
  @(negedge clk);dm_we=0;rst=1;da=0;ra1=3;ra2=3;g_we=1;g_wd=16'hFFFF;
  @(posedge clk);#1;check(rd1,0,"RF reset again");check(gout,0,"GPIO reset priority");check(dm_rd,16'h1234,"RAM retains on CPU reset");da=255;#1;check(dm_rd,16'h5678,"RAM retains addr255");
  if(errors==0)$display("PASS TV1 %0d checks",checks);else $display("FAIL TV1 %0d/%0d",errors,checks);
  $finish;
 end
endmodule
`default_nettype wire
