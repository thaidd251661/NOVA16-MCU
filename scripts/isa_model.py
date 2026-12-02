"""TV1 independent architectural model + encoder. No RTL/timing claims."""
from pathlib import Path
import re, json
ROOT=Path(__file__).resolve().parents[1]
FUN={'ADD':0,'SUB':1,'AND':2,'OR':3,'XOR':4,'SATADD':5}
def reg(s):
    if not re.fullmatch(r'R[0-7]',s): raise ValueError(s)
    return int(s[1:])
def field(s,n):
    v=int(s,0)
    if not -(1<<(n-1))<=v<(1<<(n-1)): raise ValueError(f'{v} outside signed {n}-bit')
    return v & ((1<<n)-1)
def sext(x,n): return x-(1<<n) if x&(1<<(n-1)) else x
def encode(line):
    line=line.split(';')[0].strip().upper()
    if not line:return None
    t=re.split(r'[\s,]+',line); op=t[0]; a=t[1:]
    if op in FUN and len(a)==3: return reg(a[0])<<9|reg(a[1])<<6|reg(a[2])<<3|FUN[op]
    if op=='ADDI' and len(a)==2:return 0x1000|reg(a[0])<<9|field(a[1],9)
    if op in ('LD','ST') and len(a)==2:
        m=re.fullmatch(r'\[(R[0-7])([+-](?:0X[0-9A-F]+|\d+))\]',a[1])
        if not m:raise ValueError(line)
        return (0x2000 if op=='LD' else 0x3000)|reg(a[0])<<9|reg(m[1])<<6|field(m[2],6)
    if op=='BEQ' and len(a)==3:return 0x4000|reg(a[0])<<9|reg(a[1])<<6|field(a[2],6)
    if op=='OUT' and len(a)==1:return 0x5000|reg(a[0])<<9
    if op=='HALT' and not a:return 0xF000
    if op=='.WORD' and len(a)==1:
        x=int(a[0],0)
        if not 0<=x<=65535:raise ValueError(line)
        return x
    raise ValueError(line)
def assemble(s):
    words=[x for l in s.splitlines() if (x:=encode(l)) is not None]
    if len(words)>256:raise ValueError('ROM overflow')
    return words+[0xF000]*(256-len(words))
def writehex(path,words):path.write_text(''.join(f'{x:04X}\n' for x in words))
def run(im,dm=None,limit=1000):
    r=[0]*8; d=[0]*256 if dm is None else dm.copy(); pc=0; gpio=0; trace=[]
    for _ in range(limit):
        old=pc; w=im[pc]; pc=(pc+1)&255; o=w>>12; a=(w>>9)&7; b=(w>>6)&7; c=(w>>3)&7; f=w&7; off=sext(w&63,6); dest=None; val=0
        if o==0 and f<6:
            x,y=r[b],r[c]; dest=a
            val=[x+y,x-y,x&y,x|y,x^y,max(-32768,min(32767,sext(x,16)+sext(y,16)))][f]
        elif o==1:dest=a;val=r[a]+sext(w&511,9)
        elif o==2:dest=a;val=d[(r[b]+off)&255]
        elif o==3:d[(r[b]+off)&255]=r[a]
        elif o==4 and r[a]==r[b]:pc=(old+1+off)&255
        elif o==5 and w&511==0:gpio=r[a]
        elif w==0xF000:
            trace.append({'pc':old,'word':f'{w:04X}','gpio':gpio,'rf':r.copy()})
            return {'rf':r,'ram_nonzero':{str(i):v for i,v in enumerate(d) if v},'gpio':gpio,'halted':True,'retired_model_steps':len(trace),'trace':trace}
        if dest is not None and dest!=0:r[dest]=val&65535
        trace.append({'pc':old,'word':f'{w:04X}','gpio':gpio,'rf':r.copy()})
    raise RuntimeError('model timeout')
CASES={
 'smoke':('ADDI R1,7\nST R1,[R0+0]\nLD R2,[R0+0]\nADD R3,R2,R2\nOUT R3\nHALT\nST R1,[R0+1]',{}, {1:7,2:7,3:14}, {0:7},14),
 'alu_logic':('ADDI R1,5\nADDI R2,3\nADD R3,R1,R2\nSUB R4,R1,R2\nAND R5,R1,R2\nOR R6,R1,R2\nXOR R7,R1,R2\nOUT R7\nHALT',{}, {1:5,2:3,3:8,4:2,5:1,6:7,7:6},{},6),
 'taken':('ADDI R1,1\nBEQ R1,R1,+1\nOUT R1\nHALT',{}, {1:1},{},0),
 'not_taken':('ADDI R1,1\nBEQ R1,R0,+1\nOUT R1\nHALT',{}, {1:1},{},1),
 'latest':('ADDI R1,1\nADDI R1,2\nADD R2,R1,R1\nHALT',{}, {1:3,2:6},{},0),
 'halt':('ADDI R1,9\nHALT\nST R1,[R0+1]\nOUT R1',{}, {1:9},{},0),
 'sat':('LD R1,[R0+0]\nLD R2,[R0+1]\nSATADD R3,R1,R2\nOUT R3\nHALT',{0:32767,1:1},{1:32767,2:1,3:32767},{0:32767,1:1},32767),
 'wrap_r0_illegal':('ADDI R0,9\nADDI R1,-1\nST R1,[R0-1]\nLD R2,[R0-1]\n.WORD 0xFFFF\n.WORD 0x5201\n.WORD 0x0006\nOUT R2\nHALT',{}, {1:65535,2:65535},{255:65535},65535),
 'load_store_out':('LD R1,[R0+0]\nST R1,[R0+1]\nLD R2,[R0+1]\nOUT R2\nHALT',{0:42},{1:42,2:42},{0:42,1:42},42),
 'wrong_path_halt':('BEQ R0,R0,+1\nHALT\nADDI R1,4\nOUT R1\nHALT',{}, {1:4},{},4),
 'load_branch':('LD R1,[R0+0]\nBEQ R1,R0,+1\nOUT R1\nHALT',{0:17},{1:17},{0:17},17),
 'negative_sat':('LD R1,[R0+0]\nADDI R2,-1\nSATADD R3,R1,R2\nOUT R3\nHALT',{0:32768},{1:32768,2:65535,3:32768},{0:32768},32768),
}
def main():
    results={}
    (ROOT/'tests').mkdir(exist_ok=True)
    (ROOT/'results').mkdir(exist_ok=True)
    for name,(src,initial,regs,ram,gpio) in CASES.items():
        im=assemble(src); dm=[0]*256
        for a,v in initial.items():dm[a]=v
        actual=run(im,dm); expected=[regs.get(i,0) for i in range(8)]
        assert actual['rf']==expected,(name,actual)
        assert actual['ram_nonzero']=={str(i):v for i,v in ram.items() if v},(name,actual)
        assert actual['gpio']==gpio and actual['halted'],name
        (ROOT/'tests'/f'{name}.asm').write_text(src+'\n'); writehex(ROOT/'tests'/f'{name}.hex',im);writehex(ROOT/'tests'/f'{name}_data.hex',dm)
        results[name]=actual
        print(f'PASS MODEL {name}: GPIO={gpio:04X} RF={expected}')
    for line,expected in [('ADD R3,R1,R2',0x0650),('SUB R3,R1,R2',0x0651),('ADDI R1,-256',0x1300),('ADDI R1,255',0x12FF),('LD R2,[R0-32]',0x2420),('BEQ R1,R2,+31',0x429F),('OUT R3',0x5600),('HALT',0xF000)]:
        assert encode(line)==expected,(line,hex(encode(line)),hex(expected))
    for line in ['ADDI R1,256','ADDI R1,-257','BEQ R1,R2,+32','LD R1,[R0-33]']:
        try: encode(line)
        except ValueError: pass
        else: raise AssertionError(line)
    im=assemble('BEQ R0,R0,-2')
    im[255]=encode('BEQ R0,R0,+1'); im[1]=encode('HALT')
    assert [x['pc'] for x in run(im)['trace']]==[0,255,1]
    print('PASS MODEL encoding boundaries and PC wrap; NOT HDL simulation')
    (ROOT/'results'/'model_results.json').write_text(json.dumps(results,indent=2))
if __name__=='__main__': main()
