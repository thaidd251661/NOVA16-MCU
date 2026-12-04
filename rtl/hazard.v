`timescale 1ns/1ps
// TV3: only real source operands, no false R0 dependency.
`default_nettype none
module hazard(input wire id_valid,id_use1,id_use2,input wire [2:0] id_rs1,id_rs2,
 input wire ex_valid,ex_load,input wire [2:0] ex_rd,output wire stall);
 assign stall=id_valid && ex_valid && ex_load && ex_rd!=0 &&
    ((id_use1 && id_rs1==ex_rd)||(id_use2 && id_rs2==ex_rd));
endmodule
`default_nettype wire
