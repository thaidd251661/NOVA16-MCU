# Evidence run #14
Exact tested source: [561969a83b82471a5491c60ba6ab9dd423820b6a](https://github.com/thaidd251661/NOVA16-MCU/commit/561969a83b82471a5491c60ba6ab9dd423820b6a).
[Run 47298011012](https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47298011012), simulation job 144922260104 and FPGA job 144922259781. Extracts from actual job logs, timestamps removed; raw VCD, full logs, netlists and exact source snapshot in run artifacts.
- 126/126 MCU, 63 dual oracle cases, 34 unit checks, 20,148 adder and 80,592 ALU vectors on both backends; zero compiler warnings/errors.
- iCE40 MCU RCA 42.378269 MHz, CLA 47.147575 MHz, both FAIL 50 MHz.
- Baseline comparison: [run #12](https://github.com/thaidd251661/NOVA16-MCU/actions/runs/47297939845), commit ca98744f12ae1f66650ed8a08bb93e2d7c6e62a4.
- Simulation artifact 15823445767 SHA256 c290f3860b293a0d60f064d729412c2bf7102b8c8b93e3778f87277bb2d1cfb2; FPGA artifact 15822673671 SHA256 86acff22fcf97aba68702d2f2ecea4b57d42aae35ca0ba1a60beb549c6618a8d; source artifact 15822678480 SHA256 4e6f1c0ab88f07530c3b378d31fd1b4bb1af77f1cb2f3e85f01ffa56ddf5a5b9.
- Trace samples are pre-update rising-edge snapshots. Not all internal signals are asserted known; architectural controls and valid writes checked.
