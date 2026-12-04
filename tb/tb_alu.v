// Independent arithmetic oracle: direct adders (both Cin) and ALU variants.
`timescale 1ns/1ps
`default_nettype none
module tb_alu;
 reg [15:0] a,b; reg cin; reg [2:0] op;
 wire [15:0] sr,sc,yr,yc;
 wire cr,cc,zr,nr,car,v,rZ,rN,rC,rV;
 rca16 r(.a(a),.b(b),.cin(cin),.sum(sr),.cout(cr));
 cla16 c(.a(a),.b(b),.cin(cin),.sum(sc),.cout(cc));
 alu16 #(.USE_CLA(0)) ar(.a(a),.b(b),.op(op),.y(yr),.z(zr),.n(nr),.c(car),.v(v));
 alu16 #(.USE_CLA(1)) ac(.a(a),.b(b),.op(op),.y(yc),.z(rZ),.n(rN),.c(rC),.v(rV));
 reg [15:0] edgeval[0:7];
 reg [31:0] rng=32'h6a09e667;
 integer i,j,k,t,errors=0,adder_checks=0,alu_checks=0;
 reg [16:0] ext;
 reg [15:0] ey;
 reg ec,ev;
 integer sa,sb,ss;
 function [31:0] step;
 input [31:0] x; reg [31:0] q;
 begin q=x^(x<<13);q=q^(q>>17);step=q^(q<<5);end
 endfunction
 task testpair;
 input [15:0] aa,bb;
 integer n;
 begin
   a=aa;b=bb;
   for(n=0;n<2;n=n+1)begin
     cin=n;#1;ext={1'b0,a}+{1'b0,b}+cin;adder_checks=adder_checks+1;
     if({cr,sr}!==ext || {cc,sc}!==ext)begin errors=errors+1;$display("FAIL ADDER %h %h %b",a,b,cin);end
   end
   sa=$signed(a);sb=$signed(b);
   for(n=0;n<8;n=n+1)begin
     op=n;#1;ec=0;ev=0;ey=0;
     case(n)
       0,5:begin ext={1'b0,a}+{1'b0,b};ss=sa+sb;ec=ext[16];ev=(ss>32767||ss< -32768);ey=ext[15:0];if(n==5 && ev)ey=(ss<0)?16'h8000:16'h7fff;end
       1:begin ey=a-b;ec=(a>=b);ss=sa-sb;ev=(ss>32767||ss< -32768);end
       2:ey=a&b;3:ey=a|b;4:ey=a^b;default:ey=0;
     endcase
     alu_checks=alu_checks+1;
     if({yr,zr,nr,car,v}!=={ey,(ey==0),ey[15],ec,ev} ||
        {yc,rZ,rN,rC,rV}!=={ey,(ey==0),ey[15],ec,ev})begin
       errors=errors+1;$display("FAIL ALU op=%d A=%h B=%h expected=%h %b%b got=%h %b%b / %h %b%b",n,a,b,ey,ec,ev,yr,car,v,yc,rC,rV);
     end
   end
 end
 endtask
 initial begin
   // Dump only ten directed boundary pairs, then stop recording before random tests.
   $dumpfile("results/alu_boundary.vcd");$dumpvars(0,tb_alu);
   testpair(16'hffff,16'h0001);testpair(16'h7fff,16'h0001);
   testpair(16'h0003,16'h0005);testpair(16'h0005,16'h0003);
   testpair(16'h8000,16'h0001);testpair(16'h8000,16'hffff);
   testpair(16'hf0f0,16'h0ff0);testpair(16'hf0f0,16'hf0f0);
   testpair(16'h0000,16'h0000);testpair(16'h8000,16'h8000);
   $dumpoff;
   edgeval[0]=0;edgeval[1]=1;edgeval[2]=16'h7fff;edgeval[3]=16'h8000;
   edgeval[4]=16'hffff;edgeval[5]=16'haaaa;edgeval[6]=16'h5555;edgeval[7]=16'h8001;
   for(i=0;i<8;i=i+1)for(j=0;j<8;j=j+1)testpair(edgeval[i],edgeval[j]);
   for(i=0;i<10000;i=i+1)begin rng=step(rng);a=rng[15:0];rng=step(rng);b=rng[15:0];testpair(a,b);end
   if(errors==0)$display("PASS ALU adder_vectors=%0d alu_vectors=%0d each checked on both backends",adder_checks,alu_checks);
   else $display("FAIL ALU errors=%0d",errors);
   $finish;
 end
endmodule
`default_nettype wire
