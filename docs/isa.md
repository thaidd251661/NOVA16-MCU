# ISA NOVA16 v1.0 — TV1
Quy ước thiết kế nhóm đề xuất, chưa xác nhận TV2–TV5.

| Format | [15:12] | [11:9] | [8:6] | [5:3] | [2:0] |
|---|---|---|---|---|---|
| R | 0 | rd | rs | rt | funct |
| I | 1 | r | imm9[8:6] | imm9[5:3] | imm9[2:0] |
| M | 2/3 | rt | base | offset6[5:3] | offset6[2:0] |
| B | 4 | rs | rt | offset6[5:3] | offset6[2:0] |
| OUT | 5 | r | 000 | 000 | 000 |
| HALT | F | 000 | 000 | 000 | 000 |

| Lệnh | opcode/funct | Ngữ nghĩa | Nguồn | Đích | Stage |
|---|---|---|---|---|---|
| ADD rd,rs,rt | 0/0 | (rs+rt) mod 65536 | rs,rt | rd | WB |
| SUB rd,rs,rt | 0/1 | (rs-rt) mod 65536 | rs,rt | rd | WB |
| AND rd,rs,rt | 0/2 | rs & rt | rs,rt | rd | WB |
| OR rd,rs,rt | 0/3 | rs OR rt | rs,rt | rd | WB |
| XOR rd,rs,rt | 0/4 | rs XOR rt | rs,rt | rd | WB |
| SATADD rd,rs,rt | 0/5 | clamp(signed(rs)+signed(rt),-32768,32767) | rs,rt | rd | WB |
| ADDI r,imm9 | 1/- | r ← r + sext(imm9) mod 65536 | r | r | WB |
| LD rt,[base+off6] | 2/- | rt ← DMEM[(base+sext(off6))&255] | base | rt | WB |
| ST rt,[base+off6] | 3/- | DMEM[(base+sext(off6))&255] ← rt | base,rt | — | MEM |
| BEQ rs,rt,off6 | 4/- | nếu bằng nhau, PC ← (PC_lệnh+1+sext(off6))&255 | rs,rt | — | EX |
| OUT r | 5/- | GPIO_OUT ← r | r | — | MEM |
| HALT | F000 | dừng fetch, bỏ lệnh trẻ, drain lệnh cũ | — | — | EX/drain |

- PC tăng 1 theo word, wrap modulo 256. Branch offset từ PC lệnh +1; imm9 signed -256..255, off6 -32..31. ADDI hai toán hạng.
- R0 luôn 0; ghi bỏ qua. 0000 là ADD R0,R0,R0 hợp lệ, không dùng làm bubble.
- Illegal: opcode 6..E, R funct 6/7, OUT bits [8:0] khác 0, Fxxx khác F000. Bubble no side effect, PC tiếp tục.
- Flags: z=(y==0), n=y[15], c carry thô (SUB c=1 không mượn), v signed overflow thô. SATADD z/n theo y clamp, c/v theo phép cộng thô. Logic c=v=0; op6/7 y=0,c=v=0,z=1,n=0. Không có thanh ghi flags kiến trúc.
- OUT ghi latch output riêng, không memory-map, không IN. DMEM đủ 256 word; demo cảm biến qua dữ liệu khởi tạo.
- Reset đồng bộ active-high: PC/RF/GPIO/valid/halted về 0, DMEM giữ nội dung. INIT_FILE power-up/simulation; hỗ trợ synthesis tùy part/tool.
