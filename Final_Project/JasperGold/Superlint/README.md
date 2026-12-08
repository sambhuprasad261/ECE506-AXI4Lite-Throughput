# JasperGold Superlint

Superlint and automatic formal checks. Extracts and checks structural and automatic formal properties. Read each rule finding and document the disposition of its trace.

Run from the project root.

```bash
bash JasperGold/Scripts/run.sh Superlint both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `JasperGold/Superlint/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
