`timescale 1ns/1ps
// TV1 | NOVA16 v1.0 | integration wiring; requires TV2 alu16 and TV3 pipeline_core.
`default_nettype none
module mcu16 #(
    parameter USE_CLA = 0,
    parameter IMEM_FILE = "",
    parameter DMEM_FILE = ""
)(input wire clk, rst, output wire [15:0] gpio_out, output wire halted);
    wire [7:0] instr_addr, mem_addr;
    wire [15:0] instr, rf_rd1, rf_rd2, rf_wd, alu_a, alu_b, alu_y,
                mem_wd, mem_rd, gpio_wd;
    wire [2:0] rf_ra1, rf_ra2, rf_wa, alu_op;
    wire rf_we, mem_we, gpio_we, alu_z, alu_n, alu_c, alu_v;
    imem #(.INIT_FILE(IMEM_FILE)) u_imem(.addr(instr_addr), .instr(instr));
    regfile u_rf(.clk(clk), .rst(rst), .we(rf_we && !rst), .ra1(rf_ra1),
        .ra2(rf_ra2), .wa(rf_wa), .wd(rf_wd), .rd1(rf_rd1), .rd2(rf_rd2));
    alu16 #(.USE_CLA(USE_CLA)) u_alu(.a(alu_a), .b(alu_b), .op(alu_op),
        .y(alu_y), .z(alu_z), .n(alu_n), .c(alu_c), .v(alu_v));
    dmem #(.INIT_FILE(DMEM_FILE)) u_dmem(.clk(clk), .we(mem_we && !rst),
        .addr(mem_addr), .wd(mem_wd), .rd(mem_rd));
    gpio u_gpio(.clk(clk), .rst(rst), .we(gpio_we && !rst),
        .wd(gpio_wd), .gpio_out(gpio_out));
    pipeline_core u_core(.clk(clk), .rst(rst), .instr_addr(instr_addr), .instr(instr),
        .rf_ra1(rf_ra1), .rf_ra2(rf_ra2), .rf_rd1(rf_rd1), .rf_rd2(rf_rd2),
        .rf_we(rf_we), .rf_wa(rf_wa), .rf_wd(rf_wd),
        .alu_a(alu_a), .alu_b(alu_b), .alu_op(alu_op), .alu_y(alu_y),
        .alu_z(alu_z), .alu_n(alu_n), .alu_c(alu_c), .alu_v(alu_v),
        .mem_addr(mem_addr), .mem_we(mem_we), .mem_wd(mem_wd), .mem_rd(mem_rd),
        .gpio_we(gpio_we), .gpio_wd(gpio_wd), .halted(halted));
endmodule
`default_nettype wire
