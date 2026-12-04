`timescale 1ns/1ps
// TV2: two-level 4x4 carry lookahead (not a ripple of four groups).
`default_nettype none
module cla16(input wire [15:0] a,b,input wire cin,output wire [15:0] sum,output wire cout);
 wire [15:0] p=a^b,g=a&b;
 wire [3:0] P,G;
 wire [4:0] C;
 assign C[0]=cin;
 genvar k;
 generate for(k=0;k<4;k=k+1) begin: group
   wire [3:0] pp=p[4*k+:4], gg=g[4*k+:4];
   wire [3:0] c;
   assign P[k]=&pp;
   assign G[k]=gg[3]|(pp[3]&gg[2])|(pp[3]&pp[2]&gg[1])|(pp[3]&pp[2]&pp[1]&gg[0]);
   assign c[0]=C[k];
   assign c[1]=gg[0]|(pp[0]&C[k]);
   assign c[2]=gg[1]|(pp[1]&gg[0])|(pp[1]&pp[0]&C[k]);
   assign c[3]=gg[2]|(pp[2]&gg[1])|(pp[2]&pp[1]&gg[0])|(pp[2]&pp[1]&pp[0]&C[k]);
   assign sum[4*k+:4]=pp^c;
 end endgenerate
 assign C[1]=G[0]|(P[0]&cin);
 assign C[2]=G[1]|(P[1]&G[0])|(P[1]&P[0]&cin);
 assign C[3]=G[2]|(P[2]&G[1])|(P[2]&P[1]&G[0])|(P[2]&P[1]&P[0]&cin);
 assign C[4]=G[3]|(P[3]&G[2])|(P[3]&P[2]&G[1])|(P[3]&P[2]&P[1]&G[0])|(P[3]&P[2]&P[1]&P[0]&cin);
 assign cout=C[4];
endmodule
`default_nettype wire
