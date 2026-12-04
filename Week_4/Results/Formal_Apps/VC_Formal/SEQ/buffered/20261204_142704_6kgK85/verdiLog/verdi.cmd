verdiSetActWin -dock widgetDock_<Message>
verdiWindowWorkMode -win $_Verdi_1 -formalVerification
verdiDockWidgetDisplay -dock windowDock_vcstConsole_2
srcSetPreference -vcstOpts \
           {-demo -file /u/sambhup/Documents/ECE506-AXI4Lite-Throughput/Week_4/VC_Formal/SEQ/run.tcl -prompt vcf -fmode _default -new_verdi_comm}
verdiSetActWin -dock widgetDock_MTB_SOURCE_TAB_1
schSetVCSTDelimiter -VHDLGenDelim "."
schUnifiedNetList
verdiSetPrefEnv -bSpecifyWindowTitleForDockContainer "off"
paSetPreference -brightenPowerColor on
paSetPreference -AnnotateSignal off -brightenPowerColor on
paSetPreference -AnnotateSignal off -highlightPowerObject off -brightenPowerColor \
           on
schSetVCSTDelimiter -hierDelim "."
srcSetXpropOption "tmerge"
wvSetPreference -overwrite off
wvSetPreference -getAllSignal off
simSetSimulator "-vcssv" -exec \
           "/u/sambhup/Documents/ECE506-AXI4Lite-Throughput/Week_4/Results/Formal_Apps/VC_Formal/SEQ/buffered/20261204_142704_6kgK85/vcst_rtdb/.internal/design/seq_top.exe" \
           -args
debImport "-simflow" "-smart_load_kdb" "-dbdir" \
          "/u/sambhup/Documents/ECE506-AXI4Lite-Throughput/Week_4/Results/Formal_Apps/VC_Formal/SEQ/buffered/20261204_142704_6kgK85/vcst_rtdb/.internal/design/seq_top.exe.daidir"
srcSetPreference -tabNum 16
verdiSeqDebug -xml \
           "/u/sambhup/Documents/ECE506-AXI4Lite-Throughput/Week_4/Results/Formal_Apps/VC_Formal/SEQ/buffered/20261204_142704_6kgK85/vcst_rtdb/.internal/formal/verdiSeqMapping.xml"
verdiSetActWin -dock widgetDock_VCF:GoalList
verdiSeqDebug -xml \
           "/u/sambhup/Documents/ECE506-AXI4Lite-Throughput/Week_4/Results/Formal_Apps/VC_Formal/SEQ/buffered/20261204_142704_6kgK85/vcst_rtdb/.internal/formal/verdiSeqMapping.xml"
schSetPreference -displayAbstractSrc on
debLoadUserDefinedFile \
           /u/sambhup/Documents/ECE506-AXI4Lite-Throughput/Week_4/Results/Formal_Apps/VC_Formal/SEQ/buffered/20261204_142704_6kgK85/vcst_rtdb/.internal/verdi/constant.uddb
srcSetOptions -userAnnot on -win $_nTrace1 -field 2
opVerdiComponents -xmlstr \
           "<Command delimiter=\"/\" name=\"schSession\">
<HighlightObjs clear=\"true\"/>
</Command>
"
opVerdiComponents -xmlstr \
           "<Command delimiter=\"/\" name=\"schSession\">
<HighlightObjs>
<H_Nets>
<H_Net name=\"seq_top/impl/aresetn\" text=\"C:1\" color=\"2\"/>
</H_Nets>
<H_Nets>
<H_Net name=\"seq_top/spec/aresetn\" text=\"C:1\" color=\"2\"/>
</H_Nets>
</HighlightObjs>
</Command>
"
debExit
