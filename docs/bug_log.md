# Audit log
- RCA was gate-equation structural but lacked explicit full_adder instances; replaced by 16 identical cells. New CI required before equivalence is accepted.
- Existing CI success does not imply 50 MHz timing success: nextpnr is allowed to report timing failures. Both full MCU variants failed 50 MHz in baseline run 47106812251.
- Added second independent interpreter, 10 newly reconstructed directed programs, unknown checks for control and valid writes, per-cycle trace, and boundary ALU VCD. These are not original TV3/TV4 member submissions.
- No member-specific packages found on five feature branches (all at TV1 baseline). No claim that unavailable member files were imported.
- DE2 wrapper / Quartus compile scaffold added; NOT RUN; no pin/board signoff.
- BEQ comparator optimization deferred; ISA and cycle behavior unchanged.
