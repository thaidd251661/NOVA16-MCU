`timescale 1ns/1ps
// Identical registered timing boundaries for all adder/ALU variants.
`default_nettype none
module benchmark_top #(parameter USE_CLA=0)(
 input wire clk, input wire [15:0] a,b,input wire cin,
 output reg [15:0] sum,output reg cout);
 reg [15:0] ar,br; reg ci;
 wire [15:0] s;wire co;
 generate if(USE_CLA)begin:gcla
  cla16 u(.a(ar),.b(br),.cin(ci),.sum(s),.cout(co));
 end else begin:grca
  rca16 u(.a(ar),.b(br),.cin(ci),.sum(s),.cout(co));
 end endgenerate
 always @(posedge clk)begin ar<=a;br<=b;ci<=cin;sum<=s;cout<=co;end
endmodule
module alu_benchmark_top #(parameter USE_CLA=0, ENABLE_SAT=1)(
 input wire clk,input wire [15:0] a,b,input wire [2:0] op,
 output reg [15:0] y,output reg z,n,c,v);
 reg [15:0] ar,br;reg [2:0] opr;
 wire [15:0] yr;wire zr,nr,cr,vr;
 alu16 #(.USE_CLA(USE_CLA),.ENABLE_SAT(ENABLE_SAT)) u(.a(ar),.b(br),.op(opr),.y(yr),.z(zr),.n(nr),.c(cr),.v(vr));
 always @(posedge clk)begin ar<=a;br<=b;opr<=op;y<=yr;z<=zr;n<=nr;c<=cr;v<=vr;end
endmodule
`default_nettype wire

// DE2 board wrapper; verify pinout and exact device before programming.
`default_nettype none
module de2_nova16_top #(parameter USE_CLA=0, IMEM_FILE="", DMEM_FILE="")
 (input wire CLOCK_50,input wire [0:0] KEY,output wire [17:0] LEDR);
 reg [1:0] reset_sync=2'b11;
 always @(posedge CLOCK_50) reset_sync <= {reset_sync[0],~KEY[0]};
 wire halted;wire [15:0] gpio_out;
 mcu16 #(.USE_CLA(USE_CLA),.IMEM_FILE(IMEM_FILE),.DMEM_FILE(DMEM_FILE))
   u_mcu(.clk(CLOCK_50),.rst(reset_sync[1]),.gpio_out(gpio_out),.halted(halted));
 assign LEDR={1'b0,halted,gpio_out};
endmodule
`default_nettype wire
