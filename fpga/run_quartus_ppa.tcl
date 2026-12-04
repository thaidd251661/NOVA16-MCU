# Run from repository root: quartus_sh -t fpga/run_quartus_ppa.tcl
# Quartus II 13.0 SP1 / Cyclone II. NOT RUN in current environment.
package require ::quartus::project
package require ::quartus::flow
file mkdir results/quartus
foreach variant {rca cla} {
    set use_cla [expr {$variant eq "cla" ? 1 : 0}]
    set name nova16_de2_$variant
    project_new -overwrite results/quartus/$name
    set_global_assignment -name FAMILY "Cyclone II"
    set_global_assignment -name DEVICE EP2C35F672C6
    set_global_assignment -name TOP_LEVEL_ENTITY de2_nova16_top
    foreach f [glob rtl/*.v] {set_global_assignment -name VERILOG_FILE [file normalize $f]}
    set_global_assignment -name VERILOG_FILE [file normalize fpga/benchmark_top.v]
    set_global_assignment -name SDC_FILE [file normalize fpga/nova16_50mhz.sdc]
    set_parameter -name USE_CLA $use_cla
    set_parameter -name IMEM_FILE [file normalize tests/generated/sensor_demo_im.hex]
    set_parameter -name DMEM_FILE [file normalize tests/generated/sensor_demo_dm.hex]
    set_global_assignment -name SEED 1
    export_assignments
    execute_flow -compile
    project_close
}
# This is a compile-only scaffold. Pin assignments and board signoff are deliberately absent.
