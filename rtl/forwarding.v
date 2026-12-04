`timescale 1ns/1ps
// TV3: 0=RF latched, 1=EX/MEM arithmetic, 2=MEM/WB.
`default_nettype none
module forwarding(input wire use1,use2,input wire [2:0] rs1,rs2,
 input wire m_valid,m_write,m_load,input wire [2:0] m_rd,
 input wire w_valid,w_write,input wire [2:0] w_rd,
 output reg [1:0] sel1,sel2);
 function [1:0] choose;
 input used;input [2:0] rs;
 begin
   choose=0;
   if(used && rs!=0) begin
     if(m_valid && m_write && m_rd==rs) begin
       // A matching load must be stalled earlier, never fall back to stale WB.
       if(!m_load)choose=1;
     end else if(w_valid && w_write && w_rd==rs)choose=2;
   end
 end
 endfunction
 always @* begin
   // Inline all dependencies: function's external inputs may be missed by some tools.
   sel1=0;sel2=0;
   if(use1 && rs1!=0) begin
     if(m_valid && m_write && m_rd==rs1)begin if(!m_load)sel1=1;end
     else if(w_valid && w_write && w_rd==rs1)sel1=2;
   end
   if(use2 && rs2!=0) begin
     if(m_valid && m_write && m_rd==rs2)begin if(!m_load)sel2=1;end
     else if(w_valid && w_write && w_rd==rs2)sel2=2;
   end
 end
endmodule
`default_nettype wire
