# VC Formal AEP

Automatic extracted properties. Checks properties extracted from the selected RTL. Read `aep_results.rpt` for the status of the generated checks.

Run from the project root.

```bash
bash VC_Formal/Scripts/run.sh AEP both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `VC_Formal/AEP/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
