`timescale 1ns/1ps
// TV2: one adder for ADD, SUB, SATADD.
`default_nettype none
module alu16 #(parameter USE_CLA=0, parameter ENABLE_SAT=1)
 (input wire [15:0] a,b,input wire [2:0] op,
 output reg [15:0] y, output wire z,n,output reg c,v);
 wire sub=(op==3'd1);
 wire [15:0] bx=b^{16{sub}};
 wire [15:0] s;
 wire co;
 wire ov=(~(a[15]^bx[15]))&(a[15]^s[15]);
 generate if(USE_CLA) begin: fast
   cla16 u_add(.a(a),.b(bx),.cin(sub),.sum(s),.cout(co));
 end else begin: ripple
   rca16 u_add(.a(a),.b(bx),.cin(sub),.sum(s),.cout(co));
 end endgenerate
 always @* begin
   y=0;c=0;v=0;
   case(op)
     3'd0,3'd1: begin y=s;c=co;v=ov;end
     3'd2:y=a&b;
     3'd3:y=a|b;
     3'd4:y=a^b;
     3'd5:if(ENABLE_SAT) begin
       y=ov ? (a[15]?16'h8000:16'h7fff):s;c=co;v=ov;
     end
     default:begin y=0;c=0;v=0;end
   endcase
 end
 assign z=(y==0);
 assign n=y[15];
endmodule
`default_nettype wire
