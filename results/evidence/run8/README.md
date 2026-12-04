# Immutable evidence — run 8
Source tested: `83f1116ffb8473d9733425d2022391c28c900433` (develop).
Run: https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47296491050
- Simulation job 144917214708: 63 programs x 2 backends = 126 PASS; 34 TV1 checks; 20,148 direct adder and 80,592 ALU vectors, each checked on both backends. These include ten extra operand pairs; not the unavailable original TV4 vector package.
- FPGA job 144917215112: seven iCE40 configurations routed. Full MCU timing FAIL at 50 MHz for both architectures. Workflow success is not timing signoff.
- simulation artifact 15822042527 (SHA256 23847f7d40d70cf0586cf27ee32e3d0b908ac7cd0d503d4f1d6814e7c8c9f61b), FPGA artifact 15822780841 (SHA256 0317002da4e70c7c2ff1b2c94596d17a1022d16e46130f528c4c310970f22e10). Original ZIPs available in Actions run. CSV/line extracts here are from job logs (timestamps removed). Not full job logs; full traces/VCD/route reports are in artifacts. No DE2 measurements.
- Warnings: Icarus reports missing timescale on some RTL modules; purely functional RTL has no delay controls. No width-mismatch diagnostic seen in job log. X/Z checks apply to sampled architectural controls and valid writes, not every internal bit at all times.
