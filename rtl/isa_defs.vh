`ifndef NOVA16_ISA_DEFS_VH
`define NOVA16_ISA_DEFS_VH
`define OP_R    4'h0
`define OP_ADDI 4'h1
`define OP_LD   4'h2
`define OP_ST   4'h3
`define OP_BEQ  4'h4
`define OP_OUT  4'h5
`define OP_HALT 4'hF
`define ALU_ADD 3'd0
`define ALU_SUB 3'd1
`define ALU_AND 3'd2
`define ALU_OR  3'd3
`define ALU_XOR 3'd4
`define ALU_SATADD 3'd5
`endif
