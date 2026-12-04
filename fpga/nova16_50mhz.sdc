# For DE2 wrapper only. Core benchmark uses clock.sdc (clk).
create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
# No board-level IO or hold signoff. Add verified pin and IO constraints before programming.
