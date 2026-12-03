# TV2 — ALU Innovation
## Architecture
16-bit combinational ALU. A single selected adder serves ADD, SUB and SATADD; B'=B XOR {16{sub}}, Cin=sub. SUB = A + ~B + 1 (mod 2^16). Logic AND/OR/XOR and output MUX complete 6 operations. USE_CLA is elaboration-time (not two adders in the same MCU). ENABLE_SAT defaults to 1 and is used only for comparative ALU benchmark.

## RCA and two-level CLA
For bit i, p_i=a_i XOR b_i, g_i=a_i AND b_i, s_i=p_i XOR c_i and c_(i+1)=g_i OR p_i c_i. RCA cascades 16 carry equations.
For group k (four bits), P=p3 p2 p1 p0; G=g3+p3g2+p3p2g1+p3p2p1g0 (local indices).
Within each group expand c1=g0+p0Ck; c2=g1+p1g0+p1p0Ck; c3=g2+p2g1+p2p1g0+p2p1p0Ck.
Across groups expand C1=G0+P0Cin; C2=G1+P1G0+P1P0Cin; C3=G2+P2G1+P2P1G0+P2P1P0Cin; C4=G3+P3G2+P3P2G1+P3P2P1G0+P3P2P1P0Cin. This is true lookahead at both levels. Sum uses local carry; Cout=C4.

## Flags and SATADD
V=NOT(A15 XOR B'15) AND (A15 XOR S15), for ADD and SUB. C is raw carry; SUB C=1 means no unsigned borrow. N=Y15, Z=(Y==0). Logic and invalid op set C,V=0. On signed overflow SATADD chooses 7FFF for positive or 8000 for negative overflow, preserving raw C,V. Otherwise Y=S.
Example: 30000 + 5000 gives ordinary ADD 88B8 (interpreted as -30536 signed); SATADD gives 7FFF (32767). Sensor data in DMEM at 0 and 1, result at 2 and GPIO. Sensor interface is simulated by initial data, no physical ADC.

| op | A | B | Y | Z N C V |
|---|---|---|---|---|
| ADD | FFFF | 0001 | 0000 | 1 0 1 0 |
| ADD | 7FFF | 0001 | 8000 | 0 1 0 1 |
| SUB | 0003 | 0005 | FFFE | 0 1 0 0 |
| SUB | 0005 | 0003 | 0002 | 0 0 1 0 |
| SUB | 8000 | 0001 | 7FFF | 0 0 1 1 |
| SATADD | 7FFF | 0001 | 7FFF | 0 0 0 1 |
| SATADD | 8000 | FFFF | 8000 | 0 1 1 1 |
| AND | F0F0 | 0FF0 | 00F0 | 0 0 0 0 |
| OR | F0F0 | 0FF0 | FFF0 | 0 1 0 0 |
| XOR | F0F0 | F0F0 | 0000 | 1 0 0 0 |

Theory: RCA O(n) serial carry; hierarchical lookahead reduces logical depth at cost of wider logic and routing. FPGA dedicated carry chain and synthesis optimizations may reverse the comparison. SATADD adds overflow-based saturation selection; benchmark ENABLE_SAT=0/1 on same RCA and boundaries. No physical LUT or ns claimed from formulas.
