# VC Formal FPV

Formal property verification. Proves AXI safety properties and exercises authored reachability goals. Read the proof and cover summaries, and review any COI or proof-core diagnostics.

Run from the project root.

```bash
bash VC_Formal/Scripts/run.sh FPV both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `VC_Formal/FPV/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
