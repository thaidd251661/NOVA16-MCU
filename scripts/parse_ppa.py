"""Extract only fields actually reported by Yosys / nextpnr. No guessed metrics."""
from pathlib import Path
import csv,json,collections
p=Path(__file__).resolve().parents[1]/'results'/'ppa'
rows=[]
for r in sorted(p.glob('*.report.json')):
    name=r.name.removesuffix('.report.json')
    d=json.loads(r.read_text())
    net=json.loads((p/f'{name}.json').read_text())
    top=next(m for m in net['modules'].values() if str(m.get('attributes',{}).get('top','')).endswith('1'))
    counts=collections.Counter(c['type'] for c in top['cells'].values())
    clocks=d.get('fmax',{})
    # A single internal clock is expected. Multi-clock/unreported results remain unknown.
    clock=next(iter(clocks.values())) if len(clocks)==1 else {}
    f=clock.get('achieved')
    rows.append({'variant':name,'lut4':counts['SB_LUT4'],'ff':sum(v for k,v in counts.items() if k.startswith('SB_DFF')),
      'carry':counts['SB_CARRY'],'routed_fmax_mhz':f if f is not None else 'NOT REPORTED',
      'constraint_mhz':clock.get('constraint','NOT REPORTED'),'setup_50mhz':('PASS' if f>=50 else 'FAIL') if f is not None else 'NOT REPORTED',
      'scope':'internal registered clock; no external IO/hold signoff'})
required={'rca','cla','alu_rca','alu_cla','alu_rca_no_sat','mcu_rca','mcu_cla'}
if {r['variant'] for r in rows} != required: raise SystemExit('Missing or unexpected routed reports')
if any(not isinstance(r['routed_fmax_mhz'],(int,float)) or r['routed_fmax_mhz']<=0 for r in rows): raise SystemExit('Invalid Fmax evidence')
with (p/'ppa.csv').open('w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
print((p/'ppa.csv').read_text())
