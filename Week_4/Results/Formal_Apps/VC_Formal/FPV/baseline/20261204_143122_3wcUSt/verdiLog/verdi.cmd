verdiSetActWin -dock widgetDock_<Message>
verdiWindowWorkMode -win $_Verdi_1 -formalVerification
verdiDockWidgetDisplay -dock windowDock_vcstConsole_2
srcSetPreference -vcstOpts \
           {-demo -file /u/sambhup/Documents/ECE506-AXI4Lite-Throughput/Week_4/VC_Formal/FPV/run.tcl -prompt vcf -fmode _default -new_verdi_comm}
verdiSetActWin -win $_vcstConsole_2
debExit
