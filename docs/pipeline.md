# TV3 — Control and pipeline
PC 8 bits. IF/ID: valid, PC, instruction. ID/EX: valid, PC, source indices/use, values, rd, sign-extended immediate, op and control. EX/MEM: valid, rd, ALU result, forwarded store/OUT value, regwrite/load/store/out. MEM/WB: valid, rd, selected WB value and regwrite. An invalid stage may carry stale data; valid always gates writes. Illegal decode is a bubble. RF supplies WB-to-ID bypass.

| Instruction | rs1 | rs2 | ALU op | Imm select | RegWrite | MemRead | MemWrite | Branch | OUT | HALT |
|---|---|---|---|---|---|---|---|---|---|---|
| R legal | rs | rt | funct | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| ADDI | r | — | ADD | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| LD | base | — | ADD | 1 | 1 | 1 | 0 | 0 | 0 | 0 |
| ST | base | rt | ADD | 1 | 0 | 0 | 1 | 0 | 0 | 0 |
| BEQ | rs | rt | SUB (unused for redirect) | 0 | 0 | 0 | 0 | 1 | 0 | 0 |
| OUT | r | — | ADD (unused) | 0 | 0 | 0 | 0 | 0 | 1 | 0 |
| HALT | — | — | ADD (unused) | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| Illegal | — | — | — | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

Forward independently from EX/MEM arithmetic before MEM/WB (newest value). Never forward a load address as data. Load-use: ID matches EX LD destination and actually uses that nonzero source. Hold PC & IF/ID, bubble ID/EX; EX/MEM and MEM/WB advance. MEM/WB supplies load one cycle later. Same for ST data, OUT and BEQ. For BEQ compare forwarded operands directly (fa == fb) in parallel with ALU; decoder still selects SUB, but Z is not used for redirect; target PC of branch +1+sext(offset), modulo 256. Taken flushes two younger instructions, no delay slot. HALT resolves in EX; flush young instructions, allow all older writes, then sticky halted. Reset > redirect/HALT > halt pending > stall > normal.
 
### Expected cycle charts (not HDL trace)
| LD; dependent ADD | C1 | C2 | C3 | C4 | C5 | C6 | C7 |
|---|---|---|---|---|---|---|---|
| LD | IF | ID | EX | MEM | WB | | |
| ADD | | IF | ID | ID hold | EX | MEM | WB |
| bubble | | | | EX | MEM | WB | |
The load-use penalty is one cycle because of asynchronous data read.
 
| BEQ taken | C1 | C2 | C3 | C4 | C5 | C6 | C7 | C8 |
|---|---|---|---|---|---|---|---|---|
| BEQ | IF | ID | EX | MEM | WB | | | |
| fall-through 1 | | IF | ID killed | | | | | |
| fall-through 2 | | | IF killed | | | | | |
| target | | | | IF | ID | EX | MEM | WB |
 
Not-taken: no flush, next instruction completes normally. HALT does not enter EX/MEM, but old MEM/WB must drain; asserted when both empty. VCD regression monitors stall and flush. Cycle charts are design predictions, not measurements.

Selected direct comparator tested in run #14. See [demo](demo.md) for actual traces.
