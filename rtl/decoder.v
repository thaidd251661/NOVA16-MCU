`timescale 1ns/1ps
// TV3: legal instruction decode; illegal is a side-effect-free bubble.
`default_nettype none
module decoder(input wire [15:0] instr,
 output reg legal, output reg [2:0] rs1,rs2,rd,
 output reg use1,use2,output reg [15:0] imm,
 output reg [2:0] op, output reg imm_sel,regwrite,memread,memwrite,branch,out,halt);
 always @* begin
   legal=0;rs1=0;rs2=0;rd=0;use1=0;use2=0;imm=0;op=0;
   imm_sel=0;regwrite=0;memread=0;memwrite=0;branch=0;out=0;halt=0;
   case(instr[15:12])
     4'h0: if(instr[2:0]<=3'd5) begin
       legal=1;rd=instr[11:9];rs1=instr[8:6];rs2=instr[5:3];
       use1=1;use2=1;op=instr[2:0];regwrite=1;
     end
     4'h1:begin
       legal=1;rd=instr[11:9];rs1=rd;use1=1;imm={{7{instr[8]}},instr[8:0]};
       imm_sel=1;regwrite=1;
     end
     4'h2:begin
       legal=1;rd=instr[11:9];rs1=instr[8:6];use1=1;imm={{10{instr[5]}},instr[5:0]};
       imm_sel=1;regwrite=1;memread=1;
     end
     4'h3:begin
       legal=1;rs1=instr[8:6];rs2=instr[11:9];use1=1;use2=1;
       imm={{10{instr[5]}},instr[5:0]};imm_sel=1;memwrite=1;
     end
     4'h4:begin
       legal=1;rs1=instr[11:9];rs2=instr[8:6];use1=1;use2=1;
       imm={{10{instr[5]}},instr[5:0]};op=3'd1;branch=1;
     end
     4'h5:if(instr[8:0]==0) begin legal=1;rs1=instr[11:9];use1=1;out=1;end
     4'hf:if(instr==16'hf000) begin legal=1;halt=1;end
     default:begin end
   endcase
 end
endmodule
`default_nettype wire
