# Invoke from the project root or from Directed_Comparison.
if {[info exists ::env(FINAL_PROJECT_ROOT)]} {
    set project_root $::env(FINAL_PROJECT_ROOT)
} else {
    set project_root [file normalize [pwd]]
}
if {![file isfile [file join $project_root Tools Questa run.tcl]]} {
    set project_root [file dirname $project_root]
}
if {![file isfile [file join $project_root Tools Questa run.tcl]]} {
    error "Change the Questa working directory to Final_Project and rerun this macro."
}
source [file join $project_root Tools Questa run.tcl]
axi_questa $project_root Directed_Comparison
