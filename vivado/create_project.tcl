set root [file dirname [file dirname [file normalize [info script]]]]
set part xc7a35tftg256-1
set dst [file join $root build vivado]
if {[file exists [file join $dst edge_cnn.xpr]]} {
    error "Project exists. Open build/vivado/edge_cnn.xpr or choose another output directory."
}
create_project edge_cnn $dst -part $part
add_files -norecurse [glob -directory [file join $root rtl] *.v]
add_files -fileset constrs_1 -norecurse [file join $root vivado edge_artix7.xdc]
set_property top edge_top [current_fileset]
update_compile_order -fileset sources_1
puts "Created project [file join $dst edge_cnn.xpr] for $part"
