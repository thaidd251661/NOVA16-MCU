"""Command-line interface to the frozen ISA encoder."""
from pathlib import Path
import argparse
from isa_model import assemble,writehex
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('source',type=Path); p.add_argument('output',type=Path)
    a=p.parse_args()
    writehex(a.output,assemble(a.source.read_text()))
