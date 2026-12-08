# VC Formal SEQ

Sequential equivalence. Compares each selected RTL design with its reference model. The mapped mode compares that RTL with a fresh DC netlist using the [cell models](Library/) and [mapped run commands](../../Docs/Run_Guide.md#vc-formal-seq-with-a-mapped-netlist).

Run from the project root.

```bash
bash VC_Formal/Scripts/run.sh SEQ both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `VC_Formal/SEQ/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
