"""Independent second ISA interpreter; reconstructed audit supplement."""
def execute(words,memory,limit=1000):
    r=[0]*8; m=list(memory); pc=0; out=0
    def signed(v,n): return v-2**n if v>=2**(n-1) else v
    for _ in range(limit):
        bits=f'{words[pc]:016b}'
        op=int(bits[:4],2); x=int(bits[4:7],2); y=int(bits[7:10],2)
        z=int(bits[10:13],2); fn=int(bits[13:],2)
        off=signed(int(bits[10:],2),6)
        pc=(pc+1)%256
        if op==15 and int(bits[4:],2)==0: return r,m,out
        if op==0 and fn in range(6):
            a,b=r[y],r[z]
            if fn==0: val=a+b
            elif fn==1: val=a-b
            elif fn==2: val=a&b
            elif fn==3: val=a|b
            elif fn==4: val=a^b
            else: val=min(32767,max(-32768,signed(a,16)+signed(b,16)))
            if x: r[x]=val%65536
        elif op==1 and x: r[x]=(r[x]+signed(int(bits[7:],2),9))%65536
        elif op==2 and x: r[x]=m[(r[y]+off)%256]
        elif op==3: m[(r[y]+off)%256]=r[x]
        elif op==4 and r[x]==r[y]: pc=(pc+off)%256
        elif op==5 and int(bits[7:],2)==0: out=r[x]
    raise RuntimeError('oracle timeout')
