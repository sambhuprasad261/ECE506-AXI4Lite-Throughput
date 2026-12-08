# JasperGold FPV

Formal property verification. Proves the shared assertions and looks for witnesses of the authored AXI scenarios.

Run from the project root.

```bash
bash JasperGold/Scripts/run.sh FPV both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `JasperGold/FPV/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
