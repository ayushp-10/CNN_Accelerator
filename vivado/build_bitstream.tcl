set root [file dirname [file dirname [file normalize [info script]]]]
set project_path [file join $root build vivado edge_cnn.xpr]
if {[file exists $project_path]} {
    open_project $project_path
} else {
    source [file join $root vivado create_project.tcl]
}
set reports [file join $root build reports]
file mkdir $reports
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
    error "Implementation did not finish. Inspect the Vivado run log."
}
open_run impl_1
report_utilization -file [file join $reports utilization.rpt]
report_timing_summary -report_unconstrained -file [file join $reports timing.rpt]
report_drc -file [file join $reports drc.rpt]
set slack [get_property SLACK [get_timing_paths -delay_type max -max_paths 1]]
puts "Worst setup slack = $slack ns. Review timing and DRC reports."
if {$slack < 0} { error "Setup timing failed" }
puts "Bitstream location [file join [get_property DIRECTORY [get_runs impl_1]] edge_top.bit]"
