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
