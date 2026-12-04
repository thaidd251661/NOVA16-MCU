from pathlib import Path
import csv,re
p=Path(__file__).resolve().parents[1]/'results'
pat=re.compile(r'PASS MCU case=(\S+) cla=(\d+) cycles=(\d+) stall=(\d+) taken=(\d+) gpio=([0-9a-fA-F]+)')
with (p/'test_summary.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['case','cla','cycles','stall','taken','gpio','status'])
    for line in (p/'regression.log').read_text().splitlines():
        m=pat.fullmatch(line.strip())
        if not m: raise ValueError(line)
        w.writerow([*m.groups(),'PASS'])
