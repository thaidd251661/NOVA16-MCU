"""Generate deterministic expected full machine state, independent sequential ISA model."""
from pathlib import Path
import random
from isa_model import ROOT,CASES,assemble,writehex,run,encode
def generate():
    cases={name:(assemble(src),[initial.get(i,0) for i in range(256)]) for name,(src,initial,*_) in CASES.items()}
    extra={
      'no_false_stall':('LD R1,[R0+0]\nLD R1,[R0+1]\nADDI R2,1\nHALT',{0:55,1:66}),
      'load_r0':('LD R0,[R0+0]\nADD R1,R0,R0\nHALT',{0:99}),
      'forward_store_base':('ADDI R1,3\nADDI R2,9\nST R2,[R1+0]\nLD R3,[R1+0]\nOUT R3\nHALT',{}),
      'backward_loop':('ADDI R1,5\nADDI R2,1\nSUB R1,R1,R2\nBEQ R1,R0,+1\nBEQ R0,R0,-3\nOUT R1\nHALT',{}),
      'wrong_path_store':('ADDI R1,5\nBEQ R0,R0,+2\nST R1,[R0+0]\nOUT R1\nHALT',{}),
      'wb_id':('ADDI R1,7\nADDI R2,1\nADDI R3,1\nADD R4,R1,R1\nOUT R4\nHALT',{}),
      'sensor_demo':('LD R1,[R0+0]\nLD R2,[R0+1]\nSATADD R3,R1,R2\nST R3,[R0+2]\nOUT R3\nHALT',{0:30000,1:5000}),
      'branch_zero_off':('BEQ R0,R0,0\nADDI R1,1\nOUT R1\nHALT',{}),
    }
    for name,(src,initial) in extra.items():cases[name]=(assemble(src),[initial.get(i,0) for i in range(256)])
    im=assemble('BEQ R0,R0,-2');im[255]=encode('BEQ R0,R0,+1');im[1]=encode('HALT')
    cases['pc_wrap']=(im,[0]*256)
    rng=random.Random(20261203)
    for i in range(32):
        lines=[]
        for j in range(60):
            d,a,b=[rng.randrange(8) for _ in range(3)]
            op=rng.choice(['ADD','SUB','AND','OR','XOR','SATADD','ADDI','LD','ST','OUT','BEQ'])
            if op=='ADDI':line=f'ADDI R{d},{rng.randrange(-256,256)}'
            elif op in ('LD','ST'):line=f'{op} R{d},[R{a}{rng.randrange(-32,32):+d}]'
            elif op=='OUT':line=f'OUT R{a}'
            elif op=='BEQ':line=f'BEQ R{a},R{b},+1'
            else:line=f'{op} R{d},R{a},R{b}'
            lines.append(line)
        lines.extend(['OUT R1','HALT'])
        cases[f'random_{i:02d}']=(assemble('\n'.join(lines)),[rng.randrange(65536) for _ in range(256)])
    out=ROOT/'tests'/'generated';out.mkdir(parents=True,exist_ok=True)
    for name,(im,dm) in cases.items():
        expected=run(im,dm)
        full=[expected['ram_nonzero'].get(str(i),0) for i in range(256)]
        writehex(out/f'{name}_im.hex',im);writehex(out/f'{name}_dm.hex',dm)
        writehex(out/f'{name}_expected.hex',expected['rf']+full+[expected['gpio']])
    (out/'manifest.txt').write_text('\n'.join(cases)+'\n')
    print(f'Generated {len(cases)} full-state oracle cases (not HDL results)')
if __name__=='__main__':generate()
